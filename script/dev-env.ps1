# Configure this PowerShell session for native Windows development.
# Run again in each new terminal; no user/machine environment is changed.
#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$Msys2Root = 'C:\msys64'
)

$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
    throw 'This helper requires Windows. On Linux, use script/setup-dev-env.sh.'
}

$prefix = Join-Path $Msys2Root 'ucrt64'
$bin = Join-Path $prefix 'bin'
foreach ($tool in @('cargo.exe', 'rustc.exe', 'gcc.exe', 'pkg-config.exe', 'gst-inspect-1.0.exe')) {
    if (-not (Test-Path -LiteralPath (Join-Path $bin $tool) -PathType Leaf)) {
        throw "Missing $tool in $bin. Run script/setup-dev-env.ps1 -Msys2Root '$Msys2Root' first."
    }
}

$bin = (Resolve-Path -LiteralPath $bin).Path
$prefix = Split-Path -Parent $bin
# Keep UCRT64 ahead of any existing rustup/MSVC or GStreamer installations.
$env:PATH = (@($bin) + @($env:PATH -split ';' | Where-Object { $_ -and $_ -ne $bin })) -join ';'
$env:PKG_CONFIG = Join-Path $bin 'pkg-config.exe'
$env:PKG_CONFIG_PATH = "$(Join-Path $prefix 'lib\pkgconfig');$(Join-Path $prefix 'share\pkgconfig')"
$env:PKG_CONFIG_LIBDIR = $env:PKG_CONFIG_PATH
$env:RUSTC = Join-Path $bin 'rustc.exe'
$env:RUSTDOC = Join-Path $bin 'rustdoc.exe'
$env:CARGO_BUILD_TARGET = 'x86_64-pc-windows-gnu'
$env:CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER = Join-Path $bin 'gcc.exe'
$env:GST_PLUGIN_PATH = Join-Path $prefix 'lib\gstreamer-1.0'
$env:GST_PLUGIN_SYSTEM_PATH = $env:GST_PLUGIN_PATH
$env:GST_PLUGIN_PATH_1_0 = $env:GST_PLUGIN_PATH
$env:GST_PLUGIN_SYSTEM_PATH_1_0 = $env:GST_PLUGIN_PATH
$env:GST_PLUGIN_SCANNER = Join-Path $prefix 'libexec\gstreamer-1.0\gst-plugin-scanner.exe'
$env:GST_PLUGIN_SCANNER_1_0 = $env:GST_PLUGIN_SCANNER

Write-Host "Windows development environment ready: $prefix"
Write-Host 'Build: cargo build --workspace --locked'
Write-Host 'Run:   cargo run -p hayai-playout-gtk --locked'
