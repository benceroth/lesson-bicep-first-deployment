# Asserts the deployed storage account matches what main.bicep declares.
# Reads the account name from the deployment output (override with $env:STORAGE_ACCOUNT_NAME).
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
Assert-Login

$name = $env:STORAGE_ACCOUNT_NAME
if (-not $name) {
    $name = Get-AzValue deployment group show -g $ResourceGroup -n $DeploymentName `
        --query properties.outputs.deployedStorageAccountName.value -o tsv
    if (-not $name) { throw "Could not read deployment '$DeploymentName' in '$ResourceGroup'. Did 04-deploy succeed?" }
}
Write-Host "Storage account: $name"

$saJson = Get-AzValue storage account show -g $ResourceGroup -n $name -o json | Out-String
if (-not $saJson.Trim()) { throw 'az storage account show failed.' }
$sa = $saJson | ConvertFrom-Json
$blobJson = Get-AzValue storage account blob-service-properties show -g $ResourceGroup --account-name $name -o json | Out-String
if (-not $blobJson.Trim()) { throw 'az storage account blob-service-properties show failed.' }
$blob = $blobJson | ConvertFrom-Json

$checks = [ordered]@{
    'sku'                           = @('Standard_LRS', $sa.sku.name)
    'supportsHttpsTrafficOnly'      = @($true, $sa.enableHttpsTrafficOnly)
    'minimumTlsVersion'             = @('TLS1_2', $sa.minimumTlsVersion)
    'allowBlobPublicAccess'         = @($false, $sa.allowBlobPublicAccess)
    'deleteRetentionPolicy.enabled' = @($true, $blob.deleteRetentionPolicy.enabled)
    'deleteRetentionPolicy.days'    = @(7, $blob.deleteRetentionPolicy.days)
}
$failed = 0
foreach ($k in $checks.Keys) {
    $expected, $actual = $checks[$k]
    if ($expected -eq $actual) { Write-Host "PASS  $k = $actual" }
    else { Write-Host "FAIL  $k`: expected '$expected', got '$actual'"; $failed++ }
}
if ($failed) { throw 'Drift or failure detected.' }
Write-Host 'OK: live resource matches the declaration.'
