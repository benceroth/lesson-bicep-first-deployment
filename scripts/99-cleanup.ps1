# Deletes the throwaway resource group and everything in it. Mandatory after the live path.
# Pass -Force to skip the confirmation prompt.
param([switch]$Force)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
Assert-Login

if (-not $Force) {
    $answer = Read-Host "Delete resource group '$ResourceGroup' and all its resources? [y/N]"
    if ($answer -notmatch '^[Yy]$') { Write-Host 'Aborted.'; exit 1 }
}
Invoke-Az group delete --name $ResourceGroup --yes --no-wait
Write-Host "Deletion of $ResourceGroup started. Check: az group exists -n $ResourceGroup"
