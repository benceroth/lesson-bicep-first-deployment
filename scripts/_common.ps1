# Shared settings, dot-sourced by the other scripts. Override with environment variables.
$script:ResourceGroup  = if ($env:RESOURCE_GROUP)  { $env:RESOURCE_GROUP }  else { 'rg-northstar-dev' }
$script:Location       = if ($env:LOCATION)        { $env:LOCATION }        else { 'westeurope' }
$script:DeploymentName = if ($env:DEPLOYMENT_NAME) { $env:DEPLOYMENT_NAME } else { 'northstar-storage-v1' }
$script:RootDir        = Split-Path -Parent $PSScriptRoot
$script:TemplateFile   = if ($env:TEMPLATE_FILE)   { $env:TEMPLATE_FILE }   else { Join-Path $script:RootDir 'main.bicep' }

# Windows PowerShell 5.1 turns any az stderr output (including harmless upgrade warnings)
# into terminating errors under $ErrorActionPreference = 'Stop'. These helpers rely on
# exit codes instead, which behaves the same on 5.1 and 7+.
function Invoke-Az {
    # Runs az, shows its output, and throws when it returns a non-zero exit code.
    $ErrorActionPreference = 'Continue'
    & az @args 2>&1 | ForEach-Object { if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" } }
    if ($LASTEXITCODE -ne 0) { throw "az $($args -join ' ') failed with exit code $LASTEXITCODE" }
}

function Get-AzValue {
    # Runs az and returns stdout only (stderr discarded). Returns $null on failure.
    $ErrorActionPreference = 'Continue'
    $out = & az @args 2>$null
    if ($LASTEXITCODE -ne 0) { return $null }
    return $out
}

function Assert-Login {
    $name = Get-AzValue account show --query name -o tsv
    if (-not $name) {
        throw "Not signed in. Run 'az login' (and 'az account set --subscription <id>')."
    }
    Write-Host "Subscription: $name"
}
