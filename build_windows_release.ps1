[CmdletBinding()]
param(
    [string]$QtDir = $env:QTDIR
)

$ErrorActionPreference = 'Stop'

$previousQtDir = $env:QTDIR
if (-not [string]::IsNullOrWhiteSpace($QtDir)) {
    $env:QTDIR = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($QtDir)
}

Push-Location -LiteralPath $PSScriptRoot
try {
    cmake --preset windows-release
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    cmake --build --preset windows-release --parallel
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    $releaseDir = (Get-Content -LiteralPath 'build/windows-release/release_dir.txt' -Raw).Trim()
    Write-Output "Windows release: $releaseDir"
}
finally {
    Pop-Location
    $env:QTDIR = $previousQtDir
}