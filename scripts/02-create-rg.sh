#!/usr/bin/env bash
# Creates the throwaway resource group. Safe to re-run.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"
require_login

echo "Creating resource group $RESOURCE_GROUP in $LOCATION (tagged purpose=bicep-starter-demo)..."
az group create --name "$RESOURCE_GROUP" --location "$LOCATION" --tags purpose=bicep-starter-demo --output table
