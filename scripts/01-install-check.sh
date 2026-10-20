#!/usr/bin/env bash
# Verifies that Azure CLI and the Bicep CLI are available and prints their versions.
set -euo pipefail

MIN_AZ="2.61.0"   # first CLI series this repo was written against; newer is fine
MIN_BICEP="0.30.0"

version_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]; }

if ! command -v az >/dev/null 2>&1; then
  echo "ERROR: Azure CLI (az) not found. Install: https://learn.microsoft.com/cli/azure/install-azure-cli" >&2
  exit 1
fi

az_version="$(az version --query '"azure-cli"' -o tsv)"
echo "Azure CLI : $az_version"
version_ge "$az_version" "$MIN_AZ" || { echo "ERROR: Azure CLI >= $MIN_AZ required." >&2; exit 1; }

# 'az bicep version' installs nothing; install on demand if missing.
if ! bicep_out="$(az bicep version 2>/dev/null)"; then
  echo "Bicep CLI not found; installing with 'az bicep install'..."
  az bicep install
  bicep_out="$(az bicep version 2>/dev/null)"
fi
bicep_version="$(echo "$bicep_out" | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -n1)"
echo "Bicep CLI : $bicep_version"
version_ge "$bicep_version" "$MIN_BICEP" || { echo "ERROR: Bicep >= $MIN_BICEP required. Run: az bicep upgrade" >&2; exit 1; }

echo "OK: tools are ready (offline build/lint needs no 'az login')."
