#!/usr/bin/env bash

# Native Linux development on Debian/Ubuntu, including WSL2.

# --- Stop on any error ---
set -euo pipefail

if [[ "$(uname -s)" != Linux ]] || ! command -v apt-get >/dev/null 2>&1; then
    echo 'This helper requires Debian/Ubuntu Linux. On Windows, use script/setup-dev-env.ps1.' >&2
    exit 1
fi

echo "--- [1/3] Updating package lists ---"
sudo apt-get update

echo "--- [2/3] Installing essential build tools and system libraries ---"
# build-essential: Compilers (gcc), make, etc.
# pkg-config: Helps Rust's build scripts find C libraries. CRITICAL.
# libgtk-4-dev: Development files for GTK4.
# libgstreamer1.0-dev: Development files for GStreamer core.
# libgstreamer-plugins-base1.0-dev: Dev files for essential plugins.
# gstreamer1.0-plugins-*: The actual plugin packages needed at runtime.
# gstreamer1.0-libav: FFmpeg integration for wide codec support.
# libssl-dev, libclang-dev: Common dependencies for many Rust crates.
sudo apt-get install -y \
    build-essential \
    curl \
    ca-certificates \
    pkg-config \
    libgtk-4-dev \
    libgstreamer1.0-dev \
    libgstreamer-plugins-base1.0-dev \
    gstreamer1.0-tools \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    gstreamer1.0-plugins-bad \
    gstreamer1.0-plugins-ugly \
    gstreamer1.0-libav \
    libssl-dev \
    libclang-dev

echo "--- [3/3] Installing Rust via rustup ---"
if [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi
# This checks if rustup is already installed to avoid re-running.
if ! command -v rustup &> /dev/null
then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    # Add cargo to the current shell's PATH
    source "$HOME/.cargo/env"
else
    echo "Rust is already installed. Updating..."
    rustup update stable
fi

echo '--- Checking native dependencies ---'
pkg-config --modversion gtk4 gstreamer-1.0 gstreamer-base-1.0
for plugin in uridecodebin x264enc avenc_aac flvmux rtmpsink; do
    gst-inspect-1.0 "$plugin" >/dev/null
done

echo ""
echo "--- ✅ All Done! ---"
echo "Your environment is now configured."
echo "Close and reopen your terminal for all changes to take effect, or run:"
echo "source \"\$HOME/.cargo/env\""
