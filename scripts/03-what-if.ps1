# Previews the change. Nothing is created or modified. Extra arguments go to az, e.g.
#   $env:TEMPLATE_FILE = 'exercises\01-sku-change.bicep'; .\scripts\03-what-if.ps1
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_common.ps1')
Assert-Login

Invoke-Az deployment group what-if --resource-group $ResourceGroup --template-file $TemplateFile @args
