# Offline check (no Azure login): lint + build main.bicep, then assert the security
# settings in the generated ARM JSON. This is exactly what CI runs.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')

Write-Host '== bicep lint =='
Invoke-Az bicep lint --file (Join-Path $RootDir 'main.bicep')

Write-Host '== bicep build =='
$out = Join-Path ([System.IO.Path]::GetTempPath()) "northstar-main-$([guid]::NewGuid().ToString('N')).json"
try {
    Invoke-Az bicep build --file (Join-Path $RootDir 'main.bicep') --outfile $out

    Write-Host '== assert declared settings =='
    $t = Get-Content $out -Raw | ConvertFrom-Json
    $sa = $t.resources | Where-Object type -eq 'Microsoft.Storage/storageAccounts'
    $bs = $t.resources | Where-Object type -eq 'Microsoft.Storage/storageAccounts/blobServices'
    $checks = [ordered]@{
        'sku Standard_LRS'            = ($sa.sku.name -eq 'Standard_LRS')
        'supportsHttpsTrafficOnly'    = ($sa.properties.supportsHttpsTrafficOnly -eq $true)
        'minimumTlsVersion TLS1_2'    = ($sa.properties.minimumTlsVersion -eq 'TLS1_2')
        'allowBlobPublicAccess false' = ($sa.properties.allowBlobPublicAccess -eq $false)
        'delete retention enabled'    = ($bs.properties.deleteRetentionPolicy.enabled -eq $true)
        'delete retention 7 days'     = ($bs.properties.deleteRetentionPolicy.days -eq 7)
    }
    $failed = 0
    foreach ($k in $checks.Keys) {
        if ($checks[$k]) { Write-Host "PASS  $k" } else { Write-Host "FAIL  $k"; $failed++ }
    }
    if ($failed) { throw "$failed assertion(s) failed." }
}
finally {
    Remove-Item $out -ErrorAction SilentlyContinue
}
Write-Host 'OK: offline validation passed.'
