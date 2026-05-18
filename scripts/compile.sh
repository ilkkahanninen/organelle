#!/usr/bin/env bash
# Shared Faust → Pd-external compile step. Invoked by build.sh and build-docker.sh.
# Required env vars:
#   PATCH_DIR — absolute path to the patch source folder (must contain fsynth.dsp).
#   BUILD_DIR — absolute path to the build output folder (created if missing).
set -euo pipefail

: "${PATCH_DIR:?PATCH_DIR must be set}"
: "${BUILD_DIR:?BUILD_DIR must be set}"

if ! command -v faust2puredata >/dev/null 2>&1; then
  echo "Error: faust2puredata not found. Install Faust or run inside the docker builder."
  exit 1
fi

if [ ! -f "$PATCH_DIR/fsynth.dsp" ]; then
  echo "Missing fsynth.dsp in patch folder: $PATCH_DIR"
  exit 1
fi

mkdir -p "$BUILD_DIR"
cp "$PATCH_DIR/fsynth.dsp" "$BUILD_DIR/fsynth.dsp"

cd "$BUILD_DIR"
faust2puredata fsynth.dsp

echo "Compiled fsynth.dsp -> $BUILD_DIR"
ls -1 fsynth~.* 2>/dev/null || true
