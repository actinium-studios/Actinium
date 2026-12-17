$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
Push-Location $repoRoot
try {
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
    & makensis "-NOCD" "-DVERSION=$version" "package/windows/Actinium.nsi"
    if ($LASTEXITCODE -ne 0) {
        throw "makensis failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}
