#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <patch-folder>"
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATCH_DIR="$(cd "$1" && pwd)"
BUILD_DIR="$ROOT_DIR/build/$(basename "$PATCH_DIR")"

if [ "$(uname)" = "Darwin" ]; then
  echo "Warning: building on macOS may produce a Pure Data external that is not compatible with Organelle Linux."
  echo "For Organelle deployment, use scripts/build-docker.sh instead."
fi

PATCH_DIR="$PATCH_DIR" BUILD_DIR="$BUILD_DIR" "$ROOT_DIR/scripts/compile.sh"
