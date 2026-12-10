#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="${IMAGE_NAME:-unitree-g1-ros2:jazzy}"

echo "Building ${IMAGE_NAME}..."
docker build \
  --network host \
  --tag "${IMAGE_NAME}" \
  --file "${SCRIPT_DIR}/Dockerfile" \
  "${SCRIPT_DIR}"
