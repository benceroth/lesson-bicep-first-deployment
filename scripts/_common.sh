#!/usr/bin/env bash
# Shared settings, sourced by the other scripts. Override with environment variables.
export RESOURCE_GROUP="${RESOURCE_GROUP:-rg-northstar-dev}"
export LOCATION="${LOCATION:-westeurope}"
export DEPLOYMENT_NAME="${DEPLOYMENT_NAME:-northstar-storage-v1}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export ROOT_DIR
export TEMPLATE_FILE="${TEMPLATE_FILE:-$ROOT_DIR/main.bicep}"

require_login() {
  if ! az account show >/dev/null 2>&1; then
    echo "ERROR: not signed in. Run 'az login' (and 'az account set --subscription <id>')." >&2
    exit 1
  fi
  echo "Subscription: $(az account show --query name -o tsv)"
}
