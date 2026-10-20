# Deploys the named change. Run 03-what-if first and read the result.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
Assert-Login

Invoke-Az deployment group create `
    --name $DeploymentName `
    --resource-group $ResourceGroup `
    --template-file $TemplateFile `
    --query '{deployment:name, state:properties.provisioningState, storageAccount:properties.outputs.deployedStorageAccountName.value}' `
    --output json @args
