#!/usr/bin/env bash
# Deletes the throwaway resource group and everything in it. Mandatory after the live path.
# Pass --yes to skip the confirmation prompt.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"
require_login

if [ "${1:-}" != "--yes" ]; then
  read -r -p "Delete resource group '$RESOURCE_GROUP' and all its resources? [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
fi
az group delete --name "$RESOURCE_GROUP" --yes --no-wait
echo "Deletion of $RESOURCE_GROUP started. Check: az group exists -n $RESOURCE_GROUP"
