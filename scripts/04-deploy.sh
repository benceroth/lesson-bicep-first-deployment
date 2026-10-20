#!/usr/bin/env bash
# Deploys the named change. Run 03-what-if first and read the result.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"
require_login

az deployment group create \
  --name "$DEPLOYMENT_NAME" \
  --resource-group "$RESOURCE_GROUP" \
  --template-file "$TEMPLATE_FILE" \
  --query "{deployment:name, state:properties.provisioningState, storageAccount:properties.outputs.deployedStorageAccountName.value}" \
  --output json \
  "$@"
