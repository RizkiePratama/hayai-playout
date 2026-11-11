# Install native Windows dependencies from one compatible MSYS2 repository.
#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$Msys2Root = 'C:\msys64'
)

$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
    throw 'This helper requires Windows. On Linux, use script/setup-dev-env.sh.'
}
$bash = Join-Path $Msys2Root 'usr\bin\bash.exe'
if (-not (Test-Path -LiteralPath $bash -PathType Leaf)) {
    throw "MSYS2 not found at '$Msys2Root'. Install x86_64 MSYS2 from https://www.msys2.org/ and complete pacman -Syu first. See README.md."
}

# Updating the MSYS runtime can terminate its shells. Do that separately as
# documented in the README, then install using the already updated databases.
$packages = @(
    'mingw-w64-ucrt-x86_64-rust'
    'mingw-w64-ucrt-x86_64-gcc'
    'mingw-w64-ucrt-x86_64-pkgconf'
    'mingw-w64-ucrt-x86_64-gtk4'
    'mingw-w64-ucrt-x86_64-gstreamer'
    'mingw-w64-ucrt-x86_64-gst-plugins-base'
    'mingw-w64-ucrt-x86_64-gst-plugins-good'
    'mingw-w64-ucrt-x86_64-gst-plugins-bad'
    'mingw-w64-ucrt-x86_64-gst-plugins-ugly'
    'mingw-w64-ucrt-x86_64-gst-libav'
)
$previousMsystem = $env:MSYSTEM
try {
    $env:MSYSTEM = 'UCRT64'
    Write-Host 'Installing Rust, GTK4, GStreamer and build tools (MSYS2 UCRT64)...'
    & $bash --login -c ('pacman -S --needed --noconfirm ' + ($packages -join ' '))
    if ($LASTEXITCODE -ne 0) {
        throw 'Dependency installation failed. Complete pacman -Syu in MSYS2 UCRT64 and retry this helper.'
    }
} finally {
    $env:MSYSTEM = $previousMsystem
}

& (Join-Path $PSScriptRoot 'dev-env.ps1') -Msys2Root $Msys2Root
& $env:PKG_CONFIG --modversion gtk4 gstreamer-1.0 gstreamer-base-1.0
if ($LASTEXITCODE -ne 0) {
    throw 'GTK4/GStreamer development libraries were not found by pkg-config.'
}
foreach ($plugin in @('uridecodebin', 'x264enc', 'faac', 'avenc_aac', 'flvmux', 'rtmpsink')) {
    & (Join-Path $Msys2Root 'ucrt64\bin\gst-inspect-1.0.exe') $plugin | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Required GStreamer element '$plugin' is unavailable. Check the installed plugin packages."
    }
}
Write-Host 'Setup complete. Run script/dev-env.ps1 in each new PowerShell session.'
