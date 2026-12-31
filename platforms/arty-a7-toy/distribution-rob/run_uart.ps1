# Temporarily load the ROB/PR10 bitstream, read back the full software image and run the Linux/Gemmini regression.
param(
    [Parameter(Mandatory = $true)][string]$Port,
    [Parameter(Mandatory = $true)][string]$Vivado,
    [string]$Python = 'python'
)
$ErrorActionPreference = 'Stop'
$env:PYTHONUTF8 = '1'
Push-Location -LiteralPath $PSScriptRoot
try {
    & $Python verify_bundle.py
    if ($LASTEXITCODE -ne 0) { throw 'Bundle verification failed. Programming canceled.' }
    $releaseManifest = Get-Content -LiteralPath MANIFEST.json -Raw -Encoding UTF8 | ConvertFrom-Json
    $bitDigest = $releaseManifest.files.'toy_a7_uart.bit'.sha256
    & $Python host/check_linux_gemmini.py --payload fw_payload.bin `
        --build-result LINUX_GEMMINI_BUILD.json --bitstream toy_a7_uart.bit `
        --expected-bit-sha256 $bitDigest --vivado $Vivado --port $Port
    if ($LASTEXITCODE -ne 0) { throw 'Loading or testing failed. See the records in build/.' }
} finally {
    Pop-Location
}
