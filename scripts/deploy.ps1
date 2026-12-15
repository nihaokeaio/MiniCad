param(
    [Parameter(Mandatory=$true)]
    [string]$ExePath,

    [Parameter(Mandatory=$true)]
    [string]$QtRoot,

    [Parameter(Mandatory=$true)]
    [string]$OcctPackRoot,

    [Parameter(Mandatory=$true)]
    [string]$OutputDir
)

$ErrorActionPreference="Stop"

$occtRoot = Join-Path $OcctPackRoot "opencascade-7.9.3-vc14-64"
$deployDir = (New-Item -ItemType Directory -Path $OutputDir -Force).FullName

$exeName = Split-Path -Path $ExePath -Leaf
$deployedExe = Join-Path $deployDir $exeName
Copy-Item -LiteralPath $ExePath -Destination $deployedExe

& "$QtRoot/bin/windeployqt.exe" --release --no-translations --no-compiler-runtime $deployedExe
if ($LASTEXITCODE -ne 0) {
    throw "windeployqt failed"
}

$occtDllNames = @(
    "TKBRep", "TKernel", "TKG2d", "TKG3d"
    "TKGeomAlgo", "TKGeomBase", "TKHLR", "TKMath"
    "TKMesh", "TKOpenGl", "TKPrim", "TKService"
    "TKShHealing", "TKTopAlgo", "TKV3d"
)

foreach ($name in $occtDllNames) {
    Copy-Item -LiteralPath "$occtRoot/win64/vc14/bin/$name.dll" `
        -Destination $deployDir
}

$thirdPartyRoot = Join-Path $OcctPackRoot "3rdparty-vc14-64"

$thirdPartyDlls = @(
    "tbb-2021.13.0-x64/bin/tbb12.dll"
    "jemalloc-vc14-64/bin/jemalloc.dll"
    "freetype-2.13.3-x64/bin/freetype.dll"
    "freeimage-3.18.0-x64/bin/FreeImage.dll"
    "ffmpeg-3.3.4-64/bin/avcodec-57.dll"
    "ffmpeg-3.3.4-64/bin/avformat-57.dll"
    "ffmpeg-3.3.4-64/bin/avutil-55.dll"
    "ffmpeg-3.3.4-64/bin/swscale-4.dll"
    "openvr-1.14.15-64/bin/win64/openvr_api.dll"
)

foreach ($relativePath in $thirdPartyDlls) {
    Copy-Item -LiteralPath (Join-Path $thirdPartyRoot $relativePath) `
        -Destination $deployDir
}


Copy-Item "$QtRoot/plugins/platforms/qoffscreen.dll" "$deployDir/platforms/"

@(
    "Qt + OCCT learning demo"
    "Requires Windows x64 and a compatible Microsoft Visual C++ v14 x64 Redistributable."
    "Run: $exeName"
    "Smoke check: $exeName --smoke-test"
) | Set-Content -Path "$deployDir/README.txt" -Encoding utf8

Write-Output "Deployment ready: $deployDir"