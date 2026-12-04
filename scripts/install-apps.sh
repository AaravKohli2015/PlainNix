#!/usr/bin/env bash
set -euo pipefail

# Optional application installer for PlainNix on Debian.
# Run as root, for example: sudo ./scripts/install-apps.sh --vscode --minecraft

usage() {
  cat <<'EOF'
Usage: sudo ./scripts/install-apps.sh [OPTIONS]

Options:
  --vscode           Install Microsoft's native Linux build of Visual Studio Code
  --minecraft       Install Prism Launcher (Minecraft Java Edition launcher) via Flatpak
  --windows-compat   Install Wine and Winetricks for some Windows applications
  -h, --help         Show this help

Choose one or more options. This script does not install or activate proprietary
licenses, and it does not make macOS applications runnable on Linux.
EOF
}

want_vscode=false
want_minecraft=false
want_windows_compat=false

while (($#)); do
  case "$1" in
    --vscode) want_vscode=true ;;
    --minecraft) want_minecraft=true ;;
    --windows-compat) want_windows_compat=true ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if [[ "$want_vscode" == false && "$want_minecraft" == false && "$want_windows_compat" == false ]]; then
  usage >&2
  exit 2
fi

if [[ $(id -u) -ne 0 ]]; then
  echo "Run this script with sudo: sudo ./scripts/install-apps.sh [OPTIONS]" >&2
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1 || ! command -v dpkg >/dev/null 2>&1; then
  echo "This optional installer requires a Debian-based system with apt-get and dpkg." >&2
  exit 1
fi

if [[ -r /etc/os-release ]] && ! grep -qiE 'debian|ubuntu' /etc/os-release; then
  echo "This script is intended for Debian or Ubuntu." >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update

if [[ "$want_vscode" == true ]]; then
  apt-get install -y --no-install-recommends ca-certificates curl gnupg
  install -d -m 0755 /etc/apt/keyrings
  key_tmp=$(mktemp)
  trap 'rm -f "$key_tmp"' EXIT
  curl --fail --location --silent --show-error \
    https://packages.microsoft.com/keys/microsoft.asc -o "$key_tmp"
  gpg --dearmor --yes --output /etc/apt/keyrings/microsoft.gpg "$key_tmp"
  chmod 0644 /etc/apt/keyrings/microsoft.gpg
  architecture=$(dpkg --print-architecture)
  printf 'deb [arch=%s signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/code stable main\n' \
    "$architecture" > /etc/apt/sources.list.d/vscode.list
  apt-get update
  apt-get install -y --no-install-recommends code
  rm -f "$key_tmp"
  trap - EXIT
fi

if [[ "$want_minecraft" == true ]]; then
  apt-get install -y --no-install-recommends flatpak
  if ! flatpak remote-list --system | awk '{print $1}' | grep -Fxq flathub; then
    flatpak remote-add --system --if-not-exists flathub \
      https://dl.flathub.org/repo/flathub.flatpakrepo
  fi
  flatpak install --system --assumeyes flathub org.prismlauncher.PrismLauncher
fi

if [[ "$want_windows_compat" == true ]]; then
  echo "Installing Wine and Winetricks from the configured Debian/Ubuntu repositories."
  echo "If packages are unavailable, enable the appropriate official repository components for your release; this script will not edit APT sources."
  apt-get install -y --no-install-recommends wine wine64 winetricks
fi

printf '\nRequested PlainNix applications have been installed. See docs/app-compatibility.md for limits and usage notes.\n'
