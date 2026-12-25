#!/usr/bin/env bash
# Configure un environnement déjà créé par Terraform : inventaire, Ansible, puis test de fumée.
# À lancer depuis la racine du dépôt, sur un poste ou dans GitHub Actions.
# Usage : bash scripts/configurer.sh <dev|prod>
set -euo pipefail

ENV="${1:?Usage : $0 <dev|prod>}"
TF_DIR="terraform/envs/${ENV}"

# Dans GitHub Actions (CI=true), le runner n'est pas dans la salle : le NSG refuse sa
# connexion SSH. On lui ouvre le port 22, pour sa seule adresse, le temps du déploiement.
if [ "${CI:-}" = "true" ]; then
  RG="$(terraform -chdir="$TF_DIR" output -raw resource_group_name)"
  NSG="$(terraform -chdir="$TF_DIR" output -raw nsg_name)"
  IP="$(curl -fsS https://api.ipify.org)"
  REGLE=(-g "$RG" --nsg-name "$NSG" -n ssh-pipeline -o none)

  echo "== Ouverture temporaire de SSH pour ${IP}"
  az network nsg rule create "${REGLE[@]}" --priority 110 \
    --access Allow --protocol Tcp --destination-port-ranges 22 \
    --source-address-prefixes "$IP"
  # Retirée à la sortie du script, même en cas d'échec.
  # Filet de sécurité : la règle n'existe pas dans le code, le prochain apply la supprime.
  trap 'echo "== Fermeture de SSH"; az network nsg rule delete "${REGLE[@]}"' EXIT
fi

echo "== Inventaire"
bash scripts/generer-inventaire.sh "$ENV"

cd ansible

echo "== Collections"
ansible-galaxy collection install -r requirements.yml

echo "== Attente de la connexion SSH"
ansible all -i "inventories/${ENV}" -m ansible.builtin.wait_for_connection -a "timeout=300"

echo "== Configuration"
ansible-playbook -i "inventories/${ENV}" site.yml

# Le service peut mettre quelques secondes à répondre après un redémarrage.
echo "== Test de fumée"
for essai in 1 2 3 4 5 6; do
  if ansible app -i "inventories/${ENV}" -m ansible.builtin.uri \
    -a "url=http://127.0.0.1:8501/_stcore/health"; then
    echo "Test de fumée réussi (${ENV})"
    exit 0
  fi
  echo "Pas encore de réponse (essai ${essai}), nouvel essai dans 10 secondes"
  sleep 10
done

echo "Test de fumée en échec : l'application ne répond pas sur la VM (${ENV})" >&2
exit 1
