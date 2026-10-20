# Verifies that Azure CLI and the Bicep CLI are available and prints their versions.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')

$MinAz = [version]'2.61.0'   # first CLI series this repo was written against; newer is fine
$MinBicep = [version]'0.30.0'

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Error 'Azure CLI (az) not found. Install: https://learn.microsoft.com/cli/azure/install-azure-cli'
}

$azVersion = [version]((Get-AzValue version -o json | Out-String | ConvertFrom-Json).'azure-cli')
Write-Host "Azure CLI : $azVersion"
if ($azVersion -lt $MinAz) { Write-Error "Azure CLI >= $MinAz required." }

$bicepOut = Get-AzValue bicep version | Out-String
if (-not $bicepOut.Trim()) {
    Write-Host "Bicep CLI not found; installing with 'az bicep install'..."
    Invoke-Az bicep install
    $bicepOut = Get-AzValue bicep version | Out-String
}
if ($bicepOut -notmatch '(\d+\.\d+\.\d+)') { Write-Error "Could not parse Bicep version from: $bicepOut" }
$bicepVersion = [version]$Matches[1]
Write-Host "Bicep CLI : $bicepVersion"
if ($bicepVersion -lt $MinBicep) { Write-Error "Bicep >= $MinBicep required. Run: az bicep upgrade" }

Write-Host "OK: tools are ready (offline build/lint needs no 'az login')."
