# Hayai Playout

Hayai Playout is a standalone livestreaming tool for Windows and Linux. It lets users manage playlists of local videos and HLS URLs and stream to an RTMP destination.

This project is in the early stages of development.

## Development environment

The workspace contains a Rust streaming core and a GTK4 desktop application. Both require native GStreamer libraries and plugins. Choose the instructions for your host OS below.

### Windows (native x64)

Use Windows 10/11 x64, PowerShell 5.1 or newer, Git, and [MSYS2](https://www.msys2.org/). WSL and Visual Studio Build Tools are not required for this workflow.

All build dependencies come from the **MSYS2 UCRT64** repository: Rust/Cargo, GCC, pkg-config, GTK4, GStreamer, and its runtime plugins. This follows MSYS2's [UCRT64 environment](https://www.msys2.org/docs/environments/) model and uses its [native Rust package](https://packages.msys2.org/packages/mingw-w64-ucrt-x86_64-rust). Do not mix these libraries with MSVC or another GStreamer SDK.

1. Install **x86_64 MSYS2**, using its default `C:\msys64` directory or another path without spaces. If WinGet is available, you can use:

   ```powershell
   winget install --id MSYS2.MSYS2 --exact
   ```

2. Open **MSYS2 UCRT64** from the Start menu and fully update it:

   ```bash
   pacman -Syu
   ```

   If it asks to close the terminal, accept, reopen MSYS2 UCRT64, and run the same command again until no upgrades remain. MSYS2 requires [full system updates](https://www.msys2.org/docs/updating/); this step is separate because an update can terminate MSYS2 processes.

3. Open PowerShell in the repository root and install the project dependencies:

   ```powershell
   .\script\setup-dev-env.ps1
   ```

   For a custom MSYS2 location, pass `-Msys2Root 'D:\msys64'`. The helper installs packages, configures the current terminal, and checks GTK4/GStreamer discovery plus the `uridecodebin`, `x264enc`, `faac`, `avenc_aac`, `flvmux`, and `rtmpsink` elements. It can be rerun; already installed packages are skipped. Internet access and several GB of disk space are needed for dependencies and builds.

4. In **each new PowerShell terminal**, activate the environment before using Cargo or running the executable:

   ```powershell
   .\script\dev-env.ps1
   # Custom installation:
   # .\script\dev-env.ps1 -Msys2Root 'D:\msys64'
   ```

   This changes only the current process environment. It puts UCRT64 tools and DLLs first on `PATH`, configures pkg-config and GStreamer plugin discovery, and selects the `x86_64-pc-windows-gnu` target and GCC linker. It leaves your global Rust toolchain and Cargo configuration untouched. Run the script directly in your terminal, rather than through a separate `powershell -File` process whose environment would be discarded on exit.

If PowerShell blocks local scripts, allow them for the **current terminal only**, then retry:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

### Linux / WSL2 (Debian or Ubuntu)

From the repository root:

```bash
bash ./script/setup-dev-env.sh
source "$HOME/.cargo/env"
```

The helper uses `sudo` to install build tools, GTK4, GStreamer development libraries and runtime plugins, then installs or updates stable Rust with rustup. It checks the native libraries and required streaming elements. A graphical session is required to run the UI; on WSL2, use WSLg or a configured X/Wayland server.

Use a separate Linux checkout/build directory inside the WSL filesystem. Do not share Windows `target` artifacts with Linux.

## Build, run, and test

Run these commands from the repository root after activating the appropriate environment. They work in Linux shells and in the Windows PowerShell session configured above:

```text
cargo build --workspace --locked
cargo build --workspace --locked --release
cargo run -p hayai-playout-gtk --locked
cargo test --workspace --locked
```

| Host | Debug executable | Release executable |
| --- | --- | --- |
| Linux / WSL2 | `target/debug/hayai-playout-gtk` | `target/release/hayai-playout-gtk` |
| Windows with `dev-env.ps1` | `target/x86_64-pc-windows-gnu/debug/hayai-playout-gtk.exe` | `target/x86_64-pc-windows-gnu/release/hayai-playout-gtk.exe` |

You can also launch the Windows binary directly from the activated PowerShell terminal:

```powershell
.\target\x86_64-pc-windows-gnu\debug\hayai-playout-gtk.exe
```

The executable needs the GTK4/GStreamer DLLs and plugins from MSYS2 at runtime. A release build alone is not a portable distribution; packaging those runtime dependencies is a separate step.

The existing start/stop integration test is ignored by default: it needs an RTMP server and a usable media fixture. The standard test command does not verify a live broadcast.

### Troubleshooting

- **`cargo` is missing, MSVC/link.exe errors, or missing DLLs on Windows:** rerun `script/dev-env.ps1` in the same terminal. `Get-Command cargo,rustc,gcc,pkg-config` should resolve to your MSYS2 `ucrt64\bin` directory. `rustc -vV` should show host `x86_64-pc-windows-gnu`.
- **GTK4 or GStreamer not found:** run `pkg-config --modversion gtk4 gstreamer-1.0 gstreamer-base-1.0` in the activated terminal. Rerun setup if any package is missing. Remove conflicting custom target-specific `PKG_CONFIG_*`, `RUSTFLAGS`, or SDK overrides from your terminal configuration.
- **Missing encoders or RTMP support:** check `gst-inspect-1.0 x264enc`, `gst-inspect-1.0 avenc_aac`, and `gst-inspect-1.0 rtmpsink`. The setup helpers install the base/good/bad/ugly/libav plugin sets. Select an H.264 video encoder and an AAC audio encoder (such as `faac` on Windows or `avenc_aac` on Linux) for RTMP output. Hardware encoders also need compatible hardware and drivers.
- **MSYS2 package download/signature errors:** complete the full `pacman -Syu` update in MSYS2 UCRT64, then retry setup. See [MSYS2's update troubleshooting](https://www.msys2.org/docs/updating/#potential-issues).
- **Bash reports `$'\r'` errors:** shell scripts need LF line endings. `.gitattributes` enforces this for fresh checkouts; re-check out the scripts if an older checkout converted them to CRLF.

### Cross-compilation from Linux

The supported Windows development workflow above builds **on Windows**. Installing MinGW and adding a Rust Windows target on Linux is not sufficient: cross-compilation also needs Windows GTK4/GStreamer libraries and a target-specific pkg-config sysroot. The Linux helper no longer overwrites `~/.cargo/config.toml` or claims to set up that incomplete path. If you ran an older version, review its `target.x86_64-pc-windows-gnu` linker entry before reusing that Cargo configuration elsewhere.

## License

This project is licensed under the **GNU General Public License v3.0**. See [LICENSE](LICENSE).
