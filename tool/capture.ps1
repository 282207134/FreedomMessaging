param(
    [Parameter(Mandatory)]
    [string]$Device
)

$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    & flutter drive --driver=test_driver/capture.dart --target=integration_test/capture_test.dart -d $Device
    if ($LASTEXITCODE -ne 0) { throw 'Android screenshot capture failed.' }
} finally {
    Pop-Location
}
