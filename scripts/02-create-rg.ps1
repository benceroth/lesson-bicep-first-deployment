# Creates the throwaway resource group. Safe to re-run.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
Assert-Login

Write-Host "Creating resource group $ResourceGroup in $Location (tagged purpose=bicep-starter-demo)..."
Invoke-Az group create --name $ResourceGroup --location $Location --tags purpose=bicep-starter-demo --output table
