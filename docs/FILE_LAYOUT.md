# Repository and installed-file layout

This document is the source-of-truth map for files that Vivo Linux ships today.
It follows the useful repository-to-installed-path model documented by
[Omarchy](https://github.com/omacom/omarchy), without copying Omarchy's package
design or desktop stack.

The map is intentionally limited to files currently installed by the
`vivo-linux-system` package or staged into the archiso Live root filesystem.
A source file existing in Git does not mean it is installed.

## 1. Package payload: `vivo-linux-system`

The recipe is `packaging/vivo-linux-system/PKGBUILD`. It builds one package,
currently version `0.1.0-2`, from an immutable Git commit.

| Repository source | Installed path | Owner | Behavior |
| --- | --- | --- | --- |
| `scripts/vivo-update` | `/usr/bin/vivo-update` | `vivo-linux-system` | System update entry point; performs a full `pacman -Syu`. |
| `desktop/niri/config.kdl` | `/usr/share/vivo-linux/defaults/niri/config.kdl` | `vivo-linux-system` | Reference/default Niri configuration; package upgrades do not copy it into an existing home. |
| `desktop/gpui-shell/config.toml` | `/usr/share/vivo-linux/defaults/gpuishell/config.toml` | `vivo-linux-system` | Reference/default GPUi Shell configuration; not proof that GPUi Shell itself is installed. |
| `LICENSE` | `/usr/share/licenses/vivo-linux-system/LICENSE` | `vivo-linux-system` | License text for the project-owned package content. |

The package deliberately does not install into `/home/*`, `/etc/niri`, or
`~/.config`. This preserves user-owned configuration across package upgrades.
The defaults under `/usr/share/vivo-linux/defaults/` are reference files; a
future explicit import/reset command would need its own opt-in contract and
tests.

## 2. Live image payload: archiso overlay

`build/archiso/build.sh` copies `build/archiso/overlay/**` into the
archiso profile's `airootfs/**`. The paths below are therefore paths in the
Live image root filesystem, not files installed by the package above.

| Repository source | Live image path | Purpose |
| --- | --- | --- |
| `build/archiso/overlay/etc/shadow` | `/etc/shadow` | Locks the root account in the Live environment. |
| `build/archiso/overlay/etc/skel/.bash_profile` | `/etc/skel/.bash_profile` | Starts `niri-session` only on TTY1 when available. |
| `build/archiso/overlay/etc/systemd/system/getty@tty1.service.d/autologin.conf` | `/etc/systemd/system/getty@tty1.service.d/autologin.conf` | Enables autologin only on the first virtual terminal. |
| `build/archiso/overlay/etc/sysusers.d/vivo.conf` | `/etc/sysusers.d/vivo.conf` | Declares the unprivileged Live account `vivo` (UID 1000). |
| `build/archiso/overlay/etc/tmpfiles.d/vivo-home.conf` | `/etc/tmpfiles.d/vivo-home.conf` | Creates the Live home/config directories and copies the skeleton defaults. |

The build script also stages these canonical desktop sources into the Live
skeleton:

| Repository source | Live image path | Purpose |
| --- | --- | --- |
| `desktop/niri/config.kdl` | `/etc/skel/.config/niri/config.kdl` | Niri defaults for the Live user. |
| `desktop/gpui-shell/config.toml` | `/etc/skel/.config/gpuishell/config.toml` | GPUi Shell defaults for the Live user. |

At runtime, `vivo-home.conf` copies the two skeleton files into
`/home/vivo/.config/niri/config.kdl` and
`/home/vivo/.config/gpuishell/config.toml`. This is Live-user provisioning;
it is not a system-package post-install script.

The build script generates `/etc/motd` in the prepared profile. The package
list `build/archiso/packages.x86_64` controls which Arch packages are included
in the Live image; it is build input, not a file installed into the target
root filesystem.

## 3. Repository-only files

These paths support development, packaging, validation, or documentation.
They are not copied to the installed system by the current package recipe or
archiso overlay:

- `.github/**`: CI workflows.
- `docs/**`: architecture, hardware, desktop, update, testing, and reference
  documentation.
- `scripts/test-*`: isolated validation tools, including pacman repository and Vivo keyring bootstrap tests.
- `scripts/build-pacman-repo`: assembles a locally signed repository in a new output directory; not installed.\n- `scripts/validate-vivo-keyring`: validates staged public keyring files against an explicitly approved full fingerprint; not installed.
- `build/archiso/build.sh`, `build/archiso/packages.x86_64`, and the
  archiso profile preparation logic: build inputs and tooling.
- `packaging/vivo-linux-system/PKGBUILD`, `.SRCINFO`, and package README:
  package build metadata and contributor documentation.
- `desktop/**`: canonical configuration sources; selected files are copied
  to package/Live destinations as described above.

## 4. Ownership and change rules

1. Change the canonical source under `desktop/` first; update every documented
   destination when a new copy/install rule is introduced.
2. When adding a package payload file, add its `install` rule to the
   `PKGBUILD`, regenerate `.SRCINFO` with `makepkg --printsrcinfo`, and
   extend package tests to assert the new path.
3. When adding a Live rootfs file, place it under `build/archiso/overlay/`
   unless the build script intentionally generates it. Extend
   `scripts/test-live-profile` to validate behavior and ownership.
4. Do not let package upgrades overwrite a user's home or personal system
   configuration implicitly.
5. Keep the package payload and Live overlay separate: the Live profile is not
   a substitute for a post-install package, and a package payload is not
   automatically present in the ISO.
6. Update this map whenever a shipped path, package owner, or provisioning
   behavior changes.

## 5. Deliberately not modeled yet

There is not yet a separate settings package, a first-boot provisioning
framework, a migration runner, a production signing key or published package
repository, or a GPUi Shell binary package. Local signed-repository assembly
is implemented and tested with ephemeral CI keys, but no production trust
bootstrap or publication exists. Introduce further components only with a
concrete lifecycle requirement, reproducible packaging, tests, and a clear
ownership boundary.
