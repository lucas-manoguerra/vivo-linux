#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"
RELENG_DIR="${ARCHISO_RELENG_DIR:-/usr/share/archiso/configs/releng}"
PROFILE_DIR="$SCRIPT_DIR/.work/profile"
WORK_DIR="$SCRIPT_DIR/.work/mkarchiso"
OUT_DIR="$SCRIPT_DIR/out"

usage() {
  cat <<'EOF'
Usage: build.sh [--prepare-only | --build]

  --prepare-only  Prepare a profile from the host's official archiso releng
                  template. This is the default and does not build an ISO.
  --build         Prepare the profile and invoke mkarchiso.

The script only writes below build/archiso/.work and build/archiso/out.
It does not partition, format, mount, or install to any physical disk.
EOF
}

MODE="prepare"
case "${1:---prepare-only}" in
  --prepare-only) MODE="prepare" ;;
  --build) MODE="build" ;;
  -h|--help) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac
if (($# > 1)); then usage >&2; exit 2; fi

if [[ ! -d "$RELENG_DIR" || ! -f "$RELENG_DIR/profiledef.sh" || ! -d "$RELENG_DIR/airootfs" ]]; then
  echo "ERROR: official releng profile not found at: $RELENG_DIR" >&2
  echo "Set ARCHISO_RELENG_DIR to a valid archiso releng profile directory." >&2
  exit 1
fi

rm -rf -- "$PROFILE_DIR"
mkdir -p -- "$PROFILE_DIR"
cp -a -- "$RELENG_DIR/." "$PROFILE_DIR/"

# Apply project-owned Live-session configuration over the upstream template.
if [[ -d "$SCRIPT_DIR/overlay" ]]; then
  cp -a -- "$SCRIPT_DIR/overlay/." "$PROFILE_DIR/airootfs/"
fi

install -m 0644 "$SCRIPT_DIR/packages.x86_64" "$PROFILE_DIR/packages.x86_64"
install -D -m 0644 "$REPO_ROOT/desktop/niri/config.kdl" \
  "$PROFILE_DIR/airootfs/etc/skel/.config/niri/config.kdl"
install -D -m 0644 "$REPO_ROOT/desktop/gpui-shell/config.toml" \
  "$PROFILE_DIR/airootfs/etc/skel/.config/gpuishell/config.toml"

cat > "$PROFILE_DIR/airootfs/etc/motd" <<'EOF'
vivo-linux development image
Live/testing environment only. No installer is provided.
EOF

echo "Prepared archiso profile: $PROFILE_DIR"
echo "Template: $RELENG_DIR"
echo "No ISO was built and no physical disk was modified."

if [[ $MODE == "build" ]]; then
  if [[ $EUID -ne 0 ]]; then
    echo "ERROR: run the build mode as root (required by mkarchiso)." >&2
    exit 1
  fi
  if ! command -v mkarchiso >/dev/null 2>&1; then
    echo "ERROR: mkarchiso not found. Install the archiso package on an Arch build host." >&2
    exit 1
  fi
  mkdir -p -- "$WORK_DIR" "$OUT_DIR"
  mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE_DIR"
  echo "ISO build finished. Review and test the image in a VM before any hardware test."
fi
