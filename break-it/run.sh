#!/usr/bin/env bash
# Confirms each intentionally broken template fails for its documented Bicep diagnostic.
set -euo pipefail
command -v az >/dev/null 2>&1 || { echo "ERROR: install Azure CLI and run az bicep version." >&2; exit 1; }

fail=0
for entry in '01-type-mismatch.bicep:BCP033' '02-missing-name.bicep:BCP035' '03-unresolved-symbol.bicep:BCP057'; do
  file="${entry%%:*}"
  code="${entry##*:}"
  if output="$(az bicep build --file "$(dirname "${BASH_SOURCE[0]}")/$file" --stdout 2>&1)"; then
    echo "FAIL  $file unexpectedly compiled successfully." >&2
    fail=1
  elif [[ "$output" == *"$code"* ]]; then
    echo "PASS  $file fails with $code as expected."
  else
    echo "FAIL  $file failed without expected diagnostic $code:" >&2
    printf '%s\n' "$output" >&2
    fail=1
  fi
done
(( fail == 0 )) || exit 1
echo 'OK: all deliberate failures match their expected diagnostics.'
