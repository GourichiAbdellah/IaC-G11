#!/usr/bin/env bash
set -euo pipefail

projet="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$projet"
environnement="${1:?Usage : bash scripts/generer-inventaire.sh <dev|prod>}"

case "$environnement" in
  dev|prod) ;;
  *) printf 'Environnement attendu : dev ou prod\n' >&2; exit 2 ;;
esac

ip="$(terraform -chdir="terraform/envs/$environnement" output -raw public_ip)"
destination="ansible/inventories/$environnement"
mkdir -p "$destination"

cat > "$destination/hosts.yml" <<YAML
all:
  vars:
    ansible_ssh_common_args: "-o StrictHostKeyChecking=accept-new"
  hosts:
    vm-$environnement:
      ansible_host: "$ip"
      ansible_user: azureuser
  children:
    db:
      hosts:
        vm-$environnement:
    app:
      hosts:
        vm-$environnement:
YAML

printf 'Inventaire %s écrit pour %s\n' "$environnement" "$ip"
