param(
    [string]$BinaryPath = "target/x86_64-pc-windows-gnu/release/Actinium.exe",
    [string]$OutputPath = "dist/Actinium-Setup.exe"
)

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
Push-Location $repoRoot
try {
    if (-not (Test-Path -LiteralPath $BinaryPath -PathType Leaf)) {
        throw "Could not find the application binary at '$BinaryPath'."
    }

    $metadataOutput = & cargo metadata --no-deps --format-version 1
    if ($LASTEXITCODE -ne 0) {
        throw "cargo metadata failed with exit code $LASTEXITCODE."
    }

    $metadata = $metadataOutput | ConvertFrom-Json
    $package = $metadata.packages | Where-Object { $_.name -eq "Actinium" }
    if ($null -eq $package) {
        throw "Could not find the Actinium package in cargo metadata."
    }

    $version = $package.version
    $outputDirectory = Split-Path -Parent $OutputPath
    if ($outputDirectory) {
        New-Item -ItemType Directory -Force -Path $outputDirectory | Out-Null
    }

    & makensis "-NOCD" "-DVERSION=$version" "-DBINARY_PATH=$BinaryPath" "-DOUTPUT_PATH=$OutputPath" "package/windows/Actinium.nsi"
    if ($LASTEXITCODE -ne 0) {
        throw "makensis failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}
