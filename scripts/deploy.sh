#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$ROOT_DIR/.organelle-path"

usage() {
  cat <<EOF
Usage: $0 <patch-folder> [target-organelle-path]

Deploys the patch's runtime files to the Organelle:
  - main.pd, jam.lua, description.txt (from source)
  - fsynth~.pd_linux (from build/<patch-name>/)

If target-organelle-path is omitted, uses the ORGANELLE_PATH environment
variable or the path stored in $CONFIG_FILE.

Build the patch first with scripts/build-docker.sh.
EOF
}

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
  usage
  exit 1
fi

PATCH_DIR="$(cd "$1" && pwd)"
PATCH_NAME="$(basename "$PATCH_DIR")"
BUILD_DIR="$ROOT_DIR/build/$PATCH_NAME"
EXTERNAL="$BUILD_DIR/fsynth~.pd_linux"

if [ ! -f "$EXTERNAL" ]; then
  echo "Compiled external not found: $EXTERNAL"
  echo "Run scripts/build-docker.sh $1 first."
  exit 1
fi

if [ $# -eq 2 ]; then
  TARGET_DIR="$2"
elif [ -n "${ORGANELLE_PATH:-}" ]; then
  TARGET_DIR="$ORGANELLE_PATH"
elif [ -f "$CONFIG_FILE" ]; then
  TARGET_DIR="$(cat "$CONFIG_FILE")"
else
  echo "Target path not provided and no default path configured."
  echo "Set ORGANELLE_PATH or run scripts/setup.sh --organelle-path <target>"
  exit 1
fi

STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

for f in main.pd jam.lua description.txt; do
  if [ ! -f "$PATCH_DIR/$f" ]; then
    echo "Missing required file in patch: $f"
    exit 1
  fi
  cp "$PATCH_DIR/$f" "$STAGE_DIR/"
done
cp "$EXTERNAL" "$STAGE_DIR/"

if [[ "$TARGET_DIR" != *:* ]]; then
  mkdir -p "$(dirname "$TARGET_DIR")"
fi

rsync -av --delete "$STAGE_DIR/" "$TARGET_DIR/"

echo "Deployed $PATCH_NAME to $TARGET_DIR"
