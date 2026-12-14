# Repository and installed-file layout

This document maps shipped files and development-only packaging tools. It follows the useful repository-to-installed-path model documented by Omarchy without copying its package design or desktop stack.
## 1. Package payload: vivo-linux-system
The recipe is packaging/vivo-linux-system/PKGBUILD, currently version 0.1.0-2.
| Repository source | Installed path | Owner | Behavior |
| --- | --- | --- | --- |
| scripts/vivo-update | /usr/bin/vivo-update | vivo-linux-system | Full pacman -Syu entry point. |
| desktop/niri/config.kdl | /usr/share/vivo-linux/defaults/niri/config.kdl | vivo-linux-system | Reference default; upgrades do not overwrite user config. |
| desktop/gpui-shell/config.toml | /usr/share/vivo-linux/defaults/gpuishell/config.toml | vivo-linux-system | Reference default; does not install GPUi Shell. |
| LICENSE | /usr/share/licenses/vivo-linux-system/LICENSE | vivo-linux-system | Project license. |
The package does not install into /home, /etc/niri, or ~/.config.
## 2. Keyring package recipe (not released)
packaging/vivo-linux-keyring/PKGBUILD is a guarded recipe, not a published production package. It installs only validated external material:
| Build input | Installed path | Owner |
| --- | --- | --- |
| External vivo.gpg | /usr/share/pacman/keyrings/vivo.gpg | vivo-linux-keyring |
| External vivo-trusted | /usr/share/pacman/keyrings/vivo-trusted | vivo-linux-keyring |
| External vivo-revoked | /usr/share/pacman/keyrings/vivo-revoked | vivo-linux-keyring |
| Repository LICENSE | /usr/share/licenses/vivo-linux-keyring/LICENSE | vivo-linux-keyring |
The build requires VIVO_KEYRING_SOURCE_DIR and VIVO_KEYRING_FINGERPRINT. Missing or invalid material aborts. No production key or CI fixture is committed. The recipe is not included in archiso or a production repository.
## 3. Live image payload
build/archiso/build.sh stages build/archiso/overlay into the archiso airootfs.
| Repository source | Live image path | Purpose |
| --- | --- | --- |
| overlay/etc/shadow | /etc/shadow | Locks root in Live. |
| overlay/etc/skel/.bash_profile | /etc/skel/.bash_profile | Starts Niri on TTY1 when available. |
| overlay/etc/systemd/system/getty@tty1.service.d/autologin.conf | same path | Autologin only on TTY1. |
| overlay/etc/sysusers.d/vivo.conf | /etc/sysusers.d/vivo.conf | Declares Live account. |
| overlay/etc/tmpfiles.d/vivo-home.conf | /etc/tmpfiles.d/vivo-home.conf | Creates Live home/config directories. |
The build stages Niri and GPUi Shell reference configs into /etc/skel. This is Live-user provisioning, not a package post-install hook.
## 4. Repository-only files
- .github/**: CI workflows.
- docs/**: architecture, hardware, updates, testing, and design.
- scripts/test-*: isolated validation tools.
- scripts/build-pacman-repo: local signed-repository assembly.
- scripts/validate-vivo-keyring: validates staged public keyring files.
- build/archiso/**: image profile inputs and tooling.
- packaging/*/PKGBUILD and .SRCINFO: package build metadata.
- desktop/**: canonical desktop configuration sources.
## 5. Ownership rules
1. Change canonical desktop sources under desktop/ first.
2. Regenerate .SRCINFO with makepkg --printsrcinfo after PKGBUILD changes.
3. Extend package tests for every new installed path.
4. Never overwrite user home or personal system configuration implicitly.
5. Keep package payload and Live overlay separate.
6. Update this map whenever shipped paths or ownership change.
## 6. Not available yet
There is no production signing key, published package repository, official keyring payload, GPUi Shell binary package, or validated ISO. Signed repository tests use ephemeral CI keys.