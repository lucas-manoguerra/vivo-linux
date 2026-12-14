# GPUi Shell packaging assessment

This document records the upstream review for integrating GPUi Shell into Vivo Linux.
It is an engineering assessment, not a claim that the package is ready to ship.

## Reviewed upstream revision

- Repository: https://github.com/andre-brandao/gpui-shell
- Release tag: `v0.1.3`
- Release commit: `ca401c191a5eb05d8078ab758a785a97ba3598a9`
- Application crate: `crates/app`
- Binary name: `gpuishell`
- Application version: `0.1.3`
- Rust edition: `2024`
- Rust toolchain file: `rust-toolchain.toml`, upstream-pinned to `1.95.0`
- Cargo lockfile: present; the Zed/GPUI dependencies resolve to
  `347f171a3fd00a3b672382d78348b37bd969d17c`.

The package must build with the upstream lockfile and `cargo build --locked`.
Do not replace the Zed Git revision with a floating branch or regenerate the lockfile
during a release build.

## Build dependencies and Arch mapping

The upstream Nix build definition lists OpenSSL, Fontconfig, libxkbcommon,
X11/XCB client libraries, Wayland, Vulkan loader, FreeType, PulseAudio client,
PipeWire, systemd, pkg-config, Clang/libclang (bindgen), Matugen, wl-clipboard,
and the pinned Rust toolchain.

Initial Arch package-name mapping for investigation (not yet a validated PKGBUILD):

| Upstream requirement | Candidate Arch package | Likely role |
| --- | --- | --- |
| OpenSSL | `openssl` | build + runtime |
| Fontconfig | `fontconfig` | build + runtime |
| libxkbcommon | `libxkbcommon` | build + runtime |
| X11/XCB | `libx11`, `libxcb` | build + runtime |
| Wayland | `wayland` | build + runtime |
| Vulkan loader | `vulkan-icd-loader` | build + runtime |
| FreeType | `freetype2` | build + runtime |
| PulseAudio client | `libpulse` | build + runtime |
| PipeWire | `pipewire` | build + runtime |
| systemd | `systemd-libs` (verify pkg-config metadata) | build + runtime |
| pkg-config | `pkgconf` | build |
| Clang/libclang | `clang` (verify libclang path) | build |
| Matugen | `matugen` (availability/source to verify) | runtime + build |
| wl-clipboard | `wl-clipboard` | runtime |
| Rust 1.100.1 (Vivo Linux build target) | `rustup` toolchain | build |

This list is a starting point only. Package availability, exact sonames,
pkg-config modules, and whether each dependency is needed at runtime must be
confirmed inside a clean Arch build container. The upstream Nix derivation also
uses LLVM's compiler/linker toolchain and mold; test whether Arch's default
toolchain works before adding linker overrides. Bindgen's PipeWire crates may
need additional headers and environment configuration.

## Reproducible build investigation

The upstream `flake.nix` delegates to `nix/build.nix`. That derivation:
- builds the default workspace member (`crates/app`);
- uses the checked-in `Cargo.lock`;
- invokes Cargo through Crane with a pinned Rust toolchain;
- supplies native graphics/audio/system dependencies;
- builds with LLVM and mold;
- patches the vendored `libspa-sys` and `pipewire-sys` build scripts so
  bindgen's macro fallback writes scratch files under `OUT_DIR`;
- wraps the installed executable so Matugen and wl-clipboard are on PATH.

The bindgen workaround is a specific risk for a native Arch PKGBUILD. Do not
silently omit it if a clean build demonstrates the same failure. Any patch must
be documented, minimal, and tied to the pinned upstream revision.

A future package validation sequence should use a clean Arch container:
1. Install only declared build dependencies and Rust `1.100.1`.
2. Fetch the immutable upstream commit and verify its source checksum.
3. Run `cargo build --release --locked -p gpuishell` (confirm the package
   selection against the workspace before finalizing the command).
4. Inspect the binary with `file`, `lddtree`/equivalent, and `readelf`.
5. Run the binary in a Niri Wayland session and exercise its integrations.
6. Build and inspect a pacman package without installing it on the host.

## Runtime helper commands confirmed from upstream Nix wrapper

The pinned upstream `nix/build.nix` wraps the installed `gpuishell` executable
with both Matugen and wl-clipboard on `PATH`. Its comments identify wallpaper
theming as a Matugen subprocess integration and clipboard history as a
wl-clipboard integration. These are not captured by the ELF `DT_NEEDED`
list, so a successful `ldd` check alone is insufficient.

Arch package mapping is now confirmed for the current official repositories:
`matugen` is available in `extra`, and `wl-clipboard` is the Arch package
providing `wl-copy` and `wl-paste`. The Live package manifest already lists
`wl-clipboard` but does not yet list `matugen`; do not add Matugen to the
image until the GPUi Shell license gate is resolved and its feature set is
approved for the Live profile. Matugen is a separate GPL-2.0-only package;
that license does not grant or determine the license of GPUi Shell.

The dedicated Arch build workflow now installs these helper packages and
checks that `matugen`, `wl-copy`, and `wl-paste` are present in the clean
container. This verifies helper availability in the build environment, not
that the application has been run or that every optional integration works.
The eventual pacman package must declare the appropriate runtime dependencies
and ensure these commands are on the executable's runtime `PATH`.

## Integration with Niri

The upstream installation guide documents this Niri startup entry:

```kdl
spawn-at-startup "gpuishell"
```

GPUi Shell creates its default configuration on first launch at
`~/.config/gpuishell/config.toml`. Vivo Linux will continue to ship its own
managed default configuration separately from the upstream application binary.

## Licensing and release-asset blockers

1. Confirm the upstream license and redistribution terms for the exact release
   and its bundled assets before publishing a binary package. The inspected
   `v0.1.3` source tree did not expose a root-level LICENSE, COPYING, or NOTICE
   file. Its Cargo manifests also omit package-level license metadata. The
   source tree contains an icons license file, but that does not establish the
   license of the application or all bundled assets.
2. The GitHub `v0.1.3` release metadata lists a standalone `gpuishell` asset
   of 651 bytes and an `gpuishell-x86_64-linux.tar.gz` asset of 403 bytes.
   Those sizes are not credible as a complete application binary/archive; do
   not use these release assets as installable binaries without independently
   verifying their contents and checksums.
3. Obtain an explicit license statement from the upstream maintainer before
   redistributing the application or bundled assets. Do not assume Vivo Linux's
   MIT license applies to upstream code.
4. Build on Arch Linux with Rust `1.100.1` and `--locked`.
5. Inspect the resulting binary's shared-library requirements and runtime
   behavior under Niri on Wayland.
6. Test launcher, bar, audio, brightness, network, notification, and power
   integrations before including GPUi Shell in the default Live session.

## Current decision

GPUi Shell is the intended desktop shell, but no Vivo Linux package is declared
ready yet. Keep it out of the ISO package list until licensing, dependency
closure, build reproducibility, release source integrity, and runtime tests
have passed.


## Manual Arch build check

The repository includes a dedicated workflow at
`.github/workflows/gpui-shell-build-check.yml`. It can be run manually and
runs automatically when that workflow definition changes on `main`. It clones the immutable
`v0.1.3` tag, verifies the expected commit, installs the candidate native Arch
build dependencies, installs Rust `1.100.1`, explicitly overrides the upstream
`rust-toolchain.toml` pin (`1.95.0`) with `cargo +1.100.1`, and runs
`cargo +1.100.1 build --release --locked -p gpuishell` inside a clean Arch container.
It deliberately does not upload or publish the resulting binary.

This check is a build investigation only. A successful compile would not
resolve the upstream licensing question, prove the runtime dependency closure,
or replace the required Niri/Wayland integration tests. The workflow is separate from the normal Vivo Linux CI and does not run on
every documentation or desktop change; its automatic trigger is limited to
changes in its own workflow definition.


### Vivo Linux Rust toolchain policy

Vivo Linux's selected build toolchain is Rust `1.100.1`. GPUi Shell
`v0.1.3` itself declares Rust `1.95.0` in its upstream
`rust-toolchain.toml`; the manual Arch workflow deliberately overrides that
file by invoking both `rustc +1.100.1` and `cargo +1.100.1`. The upstream
source and lockfile remain unchanged. Compilation must confirm that this newer
toolchain is compatible before the version is adopted for a distributable
package.


## Successful clean Arch build — 2026-12-14

The dedicated GitHub Actions build investigation completed successfully:
https://github.com/lucas-manoguerra/vivo-linux/actions/runs/49404790657

- Run: `1`, conclusion: success.
- Verified source: `ca401c191a5eb05d8078ab758a785a97ba3598a9` (`v0.1.3`).
- Installed and explicitly selected Rust `1.100.1`.
- Command: `cargo +1.100.1 build --release --locked -p gpuishell`.
- Cargo completed the optimized release build in approximately 7 minutes.
- `file` identified `target/release/gpuishell` as a dynamically linked x86-64 ELF PIE executable.
- No binary was uploaded, packaged, installed, or executed.

The inspected ELF `DT_NEEDED` entries are `libudev.so.1`,
`libpipewire-0.3.so.0`, `libpulse.so.0`, `libxkbcommon.so.0`,
`libgcc_s.so.1`, `libm.so.6`, and `libc.so.6`. This is only the direct
ELF dependency list; it does not establish the full runtime closure, wrapper
commands, dynamically loaded plugins, graphics stack, or desktop services.

This confirms that the pinned upstream source compiles on Arch with Rust
1.100.1 and the tested native package set. It does not prove that Rust 1.100.1
is required upstream, that the application runs under Niri, or that its source
and bundled assets may be redistributed.


## Successful clean Arch build with runtime-helper checks — 2026-12-14

The third dedicated build investigation completed successfully:
https://github.com/lucas-manoguerra/vivo-linux/actions/runs/49421399032

- Run: `3`, conclusion: success; source commit in Vivo Linux:
  `fd4df2dcc63ab817d9a0e2e2dc14138730b5fe829b3f4206e5d1d246ee485ab5`.
- The build again used upstream GPUi Shell `v0.1.3`, immutable source commit
  `ca401c191a5eb05d8078ab758a785a97ba3598a9`, and Rust `1.100.1`.
- Command: `cargo +1.100.1 build --release --locked -p gpuishell`.
- The workflow verified the executable, checked ELF metadata and dynamic
  library resolution, and confirmed `matugen`, `wl-copy`, and `wl-paste`
  are available in the clean Arch build container.
- No binary was uploaded, packaged, installed, executed, or distributed.

The matching main CI run #142 also succeeded:
https://github.com/lucas-manoguerra/vivo-linux/actions/runs/49421399091

This is stronger build-environment evidence than the first successful run,
but it remains a compile and dependency-presence check only. It does not
validate graphical runtime behavior, dynamically loaded integrations, the
complete runtime closure, or redistribution rights. The licensing and desktop
integration gates below remain unchanged.

The Nix-specific bindgen workaround was not needed in this successful clean
Arch build. Keep the licensing, package construction, runtime dependency, and
Niri/Wayland integration blockers below in force. GPUi Shell remains excluded
from the ISO package list until those gates are passed.
