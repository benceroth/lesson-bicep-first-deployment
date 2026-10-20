# Confirms each intentionally broken template fails for its documented Bicep diagnostic.
$ErrorActionPreference = 'Stop'
if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw 'Azure CLI not found; install it and run az bicep version.' }

$cases = @(
    @{ File = '01-type-mismatch.bicep'; Code = 'BCP033' }
    @{ File = '02-missing-name.bicep'; Code = 'BCP035' }
    @{ File = '03-unresolved-symbol.bicep'; Code = 'BCP057' }
)
foreach ($case in $cases) {
    $path = Join-Path $PSScriptRoot $case.File
    $output = & az bicep build --file $path --stdout 2>&1
    $exitCode = $LASTEXITCODE
    $text = ($output | ForEach-Object { "$_" }) -join "`n"
    if ($exitCode -eq 0) { throw "$($case.File) unexpectedly compiled successfully." }
    if ($text -notmatch [regex]::Escape($case.Code)) { throw "$($case.File) failed, but did not report $($case.Code):`n$text" }
    Write-Host "PASS  $($case.File) fails with $($case.Code) as expected."
}
Write-Host 'OK: all deliberate failures match their expected diagnostics.'
