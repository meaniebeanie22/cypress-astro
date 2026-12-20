#!/usr/bin/env bash
# Build the current crate for aarch64 Raspberry Pi OS (bookworm).
# Usage (from the crate directory):  ./build-pi.sh [extra cargo args, e.g. --release]
set -euo pipefail

IMAGE=pi-cross
ROOT="${TELESCOPE_ROOT:-/home/Patrick/telescope}"
HERE="$(pwd)"
DOCKERFILE="${DOCKERFILE:-$HERE/Dockerfile.pi-cross}"

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  docker build -t "$IMAGE" -f "$DOCKERFILE" "$(dirname "$DOCKERFILE")"
fi

mkdir -p "$HERE/target-pi"

TTY=()
[ -t 1 ] && TTY=(-t)

docker run --rm -i "${TTY[@]}" \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -e CARGO_HOME=/cargo-home \
  -e CARGO_TARGET_DIR="$HERE/target-pi" \
  -e TELESCOPE_ROOT="$ROOT" \
  -v pi-cross-cargo:/cargo-home \
  -v "$ROOT":"$ROOT" \
  -w "$HERE" \
  "$IMAGE" \
  cargo build --target aarch64-unknown-linux-gnu "$@"

echo
echo "Output: $HERE/target-pi/aarch64-unknown-linux-gnu/{debug,release}/"
patchelf --set-interpreter /lib/ld-linux-aarch64.so.1 $HERE/target-pi/aarch64-unknown-linux-gnu/release/cypress-server