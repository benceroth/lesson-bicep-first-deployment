#!/usr/bin/env bash
# Previews the change. Nothing is created or modified. Extra arguments go to az, e.g.
#   TEMPLATE_FILE=exercises/01-sku-change.bicep ./scripts/03-what-if.sh
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"
require_login

az deployment group what-if \
  --resource-group "$RESOURCE_GROUP" \
  --template-file "$TEMPLATE_FILE" \
  "$@"
