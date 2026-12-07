#Requires -Version 5.1
param(
    [string]$Version = "latest",
    [string]$InstallDir = "$env:LOCALAPPDATA\VideoCloud\bin"
)

$ErrorActionPreference = "Stop"
$Repo = "pericorl-tech/videocloub-plugin-release"

$Arch = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { "arm64" } else { "amd64" }
$FileName = "videocloud-p2p-daemon-windows-$Arch.exe"

if ($Version -eq "latest") {
    $BaseUrl = "https://github.com/$Repo/releases/latest/download"
} else {
    $BaseUrl = "https://github.com/$Repo/releases/download/$Version"
}

$TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("vc-p2p-install-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $TmpDir | Out-Null

try {
    $SumsPath = Join-Path $TmpDir "SHA256SUMS.txt"
    Invoke-WebRequest -UseBasicParsing -Uri "$BaseUrl/SHA256SUMS.txt" -OutFile $SumsPath

    $Line = Get-Content $SumsPath | Where-Object { $_ -match ([regex]::Escape($FileName) + "$") } | Select-Object -First 1
    if (-not $Line) {
        throw "No se encontró $FileName en SHA256SUMS.txt"
    }
    $ExpectedHash = ($Line -split "\s+")[0].ToLowerInvariant()

    $BinPath = Join-Path $TmpDir $FileName
    Invoke-WebRequest -UseBasicParsing -Uri "$BaseUrl/$FileName" -OutFile $BinPath

    $ActualHash = (Get-FileHash -Path $BinPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($ActualHash -ne $ExpectedHash) {
        throw "Error de integridad SHA-256: esperado $ExpectedHash, obtenido $ActualHash"
    }

    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    Copy-Item -Path $BinPath -Destination (Join-Path $InstallDir "videocloud-p2p-daemon.exe") -Force
    Write-Host "Instalado correctamente en $(Join-Path $InstallDir 'videocloud-p2p-daemon.exe')"
}
finally {
    if (Test-Path $TmpDir) {
        Remove-Item -Recurse -Force $TmpDir
    }
}
