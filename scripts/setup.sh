#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$ROOT_DIR/.organelle-path"

usage() {
  cat <<EOF
Usage: $0 [--organelle-path <target-path>]

Installs local development tools for Organelle patch development on macOS.

Options:
  --organelle-path <target-path>  Save the default Organelle patch target path for deploy.sh.
  --help                          Show this help message.
EOF
}

if [ $# -gt 0 ]; then
  if [ "$1" = "--help" ]; then
    usage
    exit 0
  fi
  if [ "$1" = "--organelle-path" ]; then
    if [ $# -ne 2 ]; then
      usage
      exit 1
    fi
    echo "$2" > "$CONFIG_FILE"
    echo "Saved Organelle path to $CONFIG_FILE"
    exit 0
  fi
  echo "Unknown option: $1"
  usage
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  cat <<EOF
Homebrew is required to install the local development tools.
Install it first from https://brew.sh/ then rerun this script.
EOF
  exit 1
fi

install_formula_if_missing() {
  if ! command -v "$1" >/dev/null 2>&1; then
    brew install "$2"
  else
    echo "$1 is already installed"
  fi
}

install_formula_if_missing faust2puredata faust
install_formula_if_missing rsync rsync

shopt -s nullglob
pd_apps=(/Applications/Pd*.app)
shopt -u nullglob
if [ ${#pd_apps[@]} -eq 0 ]; then
  brew install --cask pd
else
  echo "pd is already installed (${pd_apps[0]})"
fi

echo "Local development tools are installed."

echo "Next steps:"
echo "  1. Run scripts/build.sh <patch-folder> to compile a patch."
echo "  2. Run scripts/deploy.sh <patch-folder> [target] to copy the patch to your Organelle."
echo "If you want to use a default Organelle deploy path, run:"
echo "  scripts/setup.sh --organelle-path /Volumes/Organelle/Patches/my-patch"
