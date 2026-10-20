#!/usr/bin/env bash
# Asserts the deployed storage account matches what main.bicep declares.
# Reads the account name from the deployment output (override with STORAGE_ACCOUNT_NAME).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"
require_login

name="${STORAGE_ACCOUNT_NAME:-$(az deployment group show -g "$RESOURCE_GROUP" -n "$DEPLOYMENT_NAME" \
  --query properties.outputs.deployedStorageAccountName.value -o tsv)}"
echo "Storage account: $name"

fail=0
check() { # description expected actual
  if [ "$2" = "$3" ]; then echo "PASS  $1 = $3"; else echo "FAIL  $1: expected '$2', got '$3'"; fail=1; fi
}

props="$(az storage account show -g "$RESOURCE_GROUP" -n "$name" \
  --query "[sku.name, enableHttpsTrafficOnly, minimumTlsVersion, allowBlobPublicAccess]" -o tsv | tr -d '\r' | paste -sd'|' -)"
IFS='|' read -r sku https tls pub <<<"$props"
retention="$(az storage account blob-service-properties show -g "$RESOURCE_GROUP" --account-name "$name" \
  --query "[deleteRetentionPolicy.enabled, deleteRetentionPolicy.days]" -o tsv | tr -d '\r' | paste -sd'|' -)"
IFS='|' read -r ret_enabled ret_days <<<"$retention"

# az prints booleans as True/False in tsv; compare case-insensitively.
lc() { echo "$1" | tr '[:upper:]' '[:lower:]'; }
check "sku"                          "Standard_LRS" "$sku"
check "supportsHttpsTrafficOnly"     "true"         "$(lc "$https")"
check "minimumTlsVersion"            "TLS1_2"       "$tls"
check "allowBlobPublicAccess"        "false"        "$(lc "$pub")"
check "deleteRetentionPolicy.enabled" "true"        "$(lc "$ret_enabled")"
check "deleteRetentionPolicy.days"   "7"            "$ret_days"

[ "$fail" -eq 0 ] && echo "OK: live resource matches the declaration." || { echo "Drift or failure detected." >&2; exit 1; }
