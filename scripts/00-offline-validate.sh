#!/usr/bin/env bash
# Offline check (no Azure login): lint + build main.bicep, then assert the security
# settings in the generated ARM JSON. This is exactly what CI runs.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

echo "== bicep lint =="
az bicep lint --file "$ROOT_DIR/main.bicep"

echo "== bicep build =="
out="$(mktemp -d)/main.json"
az bicep build --file "$ROOT_DIR/main.bicep" --outfile "$out"

echo "== assert declared settings =="
python3 - "$out" <<'PY'
import json, sys
t = json.load(open(sys.argv[1], encoding="utf-8"))
res = {r["type"]: r for r in t["resources"]}
sa = res["Microsoft.Storage/storageAccounts"]
bs = res["Microsoft.Storage/storageAccounts/blobServices"]
checks = {
    "sku Standard_LRS": sa["sku"]["name"] == "Standard_LRS",
    "supportsHttpsTrafficOnly": sa["properties"]["supportsHttpsTrafficOnly"] is True,
    "minimumTlsVersion TLS1_2": sa["properties"]["minimumTlsVersion"] == "TLS1_2",
    "allowBlobPublicAccess false": sa["properties"]["allowBlobPublicAccess"] is False,
    "delete retention enabled": bs["properties"]["deleteRetentionPolicy"]["enabled"] is True,
    "delete retention 7 days": bs["properties"]["deleteRetentionPolicy"]["days"] == 7,
}
bad = [k for k, ok in checks.items() if not ok]
for k, ok in checks.items():
    print(("PASS  " if ok else "FAIL  ") + k)
sys.exit(1 if bad else 0)
PY
echo "OK: offline validation passed."
