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
- Rust toolchain file: `rust-toolchain.toml`, pinned to `1.95.0`
- Cargo lockfile: present; the Zed/GPUI dependencies resolve to
  `347f171a3fd00a3b672382d78348b37bd969d17c`.

The package must build with the upstream lockfile and `cargo build --locked`.
Do not replace the Zed Git revision with a floating branch or regenerate the lockfile
during a release build.

## Build and runtime dependencies identified upstream

The upstream Nix build definition lists the following native dependencies:

- OpenSSL
- Fontconfig
- libxkbcommon
- X11 and XCB client libraries
- Wayland
- Vulkan loader
- FreeType
- PulseAudio client library
- PipeWire
- systemd
- pkg-config
- Clang/libclang (bindgen)
- Matugen
- wl-clipboard
- A Rust toolchain matching `1.95.0`

Arch package names and whether each dependency belongs in `depends`,
`makedepends`, or optional dependencies must be verified against the actual
build before publishing a PKGBUILD. In particular, GPUI's graphics stack and
bindgen can expose additional transitive build requirements.

## Integration with Niri

The upstream installation guide documents this Niri startup entry:

```kdl
spawn-at-startup "gpuishell"
```

GPUi Shell creates its default configuration on first launch at
`~/.config/gpuishell/config.toml`. Vivo Linux will continue to ship its own
managed default configuration separately from the upstream application binary.

## Packaging blockers and validation

1. Confirm the upstream license and redistribution terms for the exact release
   and its bundled assets before publishing a binary package. The inspected
   `v0.1.3` repository tree did not expose a root-level LICENSE, COPYING, or
   NOTICE file. Its Cargo manifests also omit package-level license metadata.
   Obtain an explicit license statement from the upstream maintainer before
   redistributing the application or bundled assets; do not assume Vivo Linux's
   MIT license applies to upstream code.
2. Verify whether the upstream release binary assets are complete, reproducible,
   and suitable for redistribution. Prefer a source build until that is confirmed.
3. Build on Arch Linux with the pinned Rust toolchain and `--locked`.
4. Inspect the resulting binary's shared-library requirements and runtime
   behavior under Niri on Wayland.
5. Test launcher, bar, audio, brightness, network, notification, and power
   integrations before including GPUi Shell in the default Live session.

## Current decision

GPUi Shell is the intended desktop shell, but no Vivo Linux package is declared
ready yet. Keep it out of the ISO package list until licensing, dependency
closure, build reproducibility, and runtime tests have passed.
