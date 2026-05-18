#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <patch-folder>"
  echo
  echo "Builds the patch's Faust DSP inside a linux/arm/v7 container so the"
  echo "produced fsynth~.pd_linux external is compatible with Organelle M."
  echo "Artifacts land in <repo>/build/<patch-name>/."
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATCH_DIR="$(cd "$1" && pwd)"
PATCH_NAME="$(basename "$PATCH_DIR")"
BUILD_DIR="$ROOT_DIR/build/$PATCH_NAME"
PLATFORM="${ORGANELLE_PLATFORM:-linux/arm/v7}"
IMAGE="${ORGANELLE_BUILDER_IMAGE:-organelle-builder:bookworm-armv7}"

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: docker not found in PATH."
  exit 1
fi

if [ ! -f "$PATCH_DIR/fsynth.dsp" ]; then
  echo "fsynth.dsp not found in patch folder: $PATCH_DIR"
  exit 1
fi

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "Building builder image $IMAGE for $PLATFORM (one-time, may take a few minutes)..."
  docker buildx build \
    --platform "$PLATFORM" \
    --load \
    -t "$IMAGE" \
    "$ROOT_DIR/docker"
fi

mkdir -p "$BUILD_DIR"

docker run --rm \
  --platform "$PLATFORM" \
  -v "$PATCH_DIR":/patch:ro \
  -v "$BUILD_DIR":/build \
  -v "$ROOT_DIR/scripts":/scripts:ro \
  -e PATCH_DIR=/patch \
  -e BUILD_DIR=/build \
  "$IMAGE" \
  /scripts/compile.sh

echo "Built $PATCH_NAME -> $BUILD_DIR (target $PLATFORM)"
