#!/usr/bin/env bash
# Étape 1 du TP4, une fois par groupe : crée l'identité Azure du pipeline et sa confiance envers GitHub.
# Usage : bash scripts/creer-identite-pipeline.sh <groupe> <compte>/<depot> <compte de stockage de l'état>
# Exemple : bash scripts/creer-identite-pipeline.sh g1 moncompte/projet-iac-g1 sttfstateg1XXXXX
set -euo pipefail

G="${1:?Usage : $0 <groupe> <compte>/<depot> <compte de stockage>}"
REPO="${2:?Dépôt GitHub attendu, sous la forme compte/depot}"
SA="${3:?Nom du compte de stockage attendu}"
LOCATION="${4:-francecentral}"

# Depuis le 15 juillet 2026, GitHub désigne un nouveau dépôt par son nom et son numéro :
# repo:<compte>@<numéro>/<depot>@<numéro>. On lit les numéros sur GitHub (gh auth login avant).
# Dépôt créé avant cette date : le sujet reste sans numéros, remplacer la ligne suivante par P="$REPO".
P=$(gh api "repos/$REPO" --jq '"\(.owner.login)@\(.owner.id)/\(.name)@\(.id)"')

az group create -n "rg-pipeline-$G" -l "$LOCATION" -o none
az identity create -g "rg-pipeline-$G" -n "id-pipeline-$G" -o none
PID=$(az identity show -g "rg-pipeline-$G" -n "id-pipeline-$G" --query principalId -o tsv)

# Droits : créer les ressources, lire et verrouiller l'état
az role assignment create --assignee-object-id "$PID" \
  --assignee-principal-type ServicePrincipal --role Contributor \
  --scope "/subscriptions/$(az account show --query id -o tsv)" -o none
az role assignment create --assignee-object-id "$PID" \
  --assignee-principal-type ServicePrincipal \
  --role "Storage Blob Data Contributor" \
  --scope "$(az storage account show -g "rg-tfstate-$G" -n "$SA" --query id -o tsv)" -o none

# Confiance : les jetons émis par GitHub pour ce dépôt, dans quatre contextes
for S in pull_request ref:refs/heads/main environment:dev environment:prod; do
  az identity federated-credential create -g "rg-pipeline-$G" \
    --identity-name "id-pipeline-$G" -n "gh-${S//[:\/]/-}" \
    --issuer https://token.actions.githubusercontent.com \
    --subject "repo:$P:$S" \
    --audiences api://AzureADTokenExchange -o none
done

echo "Identité créée. Valeur à mettre dans la variable AZURE_CLIENT_ID du dépôt :"
az identity show -g "rg-pipeline-$G" -n "id-pipeline-$G" --query clientId -o tsv
