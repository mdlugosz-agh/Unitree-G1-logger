#!/usr/bin/env bash
set -eo pipefail

# Add or remove topics to change what is recorded.
TOPICS=(
  "/livox/lidar"
  "/livox/imu"
  "/camera/camera/color/image_raw/compressed"
  "/camera/camera/depth/image_rect_raw"
  "/camera/camera/depth/camera_info"
  "/camera/camera/color/camera_info"
  "/camera/camera/accel/imu_info"
  "/camera/camera/accel/metadata"
  "/camera/camera/color/metadata"
  "/camera/camera/depth/metadata"
  "/camera/camera/accel/sample"
  "/camera/camera/extrinsics/depth_to_accel"
  "/camera/camera/extrinsics/depth_to_color"
  "/camera/camera/extrinsics/depth_to_gyro"
  "/camera/camera/gyro/imu_info"
  "/camera/camera/gyro/metadata"
  "/camera/camera/gyro/sample"
  "/tf_static"
)

if [[ ! -f /.dockerenv ]]; then
  echo "This script must be run from inside the Unitree Docker container." >&2
  exit 1
fi

if [[ ${#TOPICS[@]} -eq 0 ]]; then
  echo "No topics configured. Edit the TOPICS array at the beginning of this script." >&2
  exit 1
fi

ROS_DISTRO="${ROS_DISTRO:-jazzy}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="${SCRIPT_DIR}/../unitree/data"
QOS_OVERRIDES_FILE="${SCRIPT_DIR}/qos_overrides.yaml"
TIMESTAMP="$(date '+%Y%m%d_%H%M')"
BAG_PATH="${DATA_DIR}/${TIMESTAMP}"

if [[ -e "${BAG_PATH}" ]]; then
  echo "Bag directory already exists: ${BAG_PATH}" >&2
  echo "The log was not started to avoid overwriting existing data." >&2
  exit 1
fi

if [[ ! -f "${QOS_OVERRIDES_FILE}" ]]; then
  echo "QoS overrides file not found: ${QOS_OVERRIDES_FILE}" >&2
  exit 1
fi

source "/opt/ros/${ROS_DISTRO}/setup.bash"

if [[ -f /opt/ros_ws/install/setup.bash ]]; then
  source /opt/ros_ws/install/setup.bash
elif [[ -f /workspace/ros_ws/install/setup.bash ]]; then
  source /workspace/ros_ws/install/setup.bash
fi

mkdir -p "${DATA_DIR}"

echo "Recording topics:"
printf '  %s\n' "${TOPICS[@]}"
echo "Output directory: ${BAG_PATH}"
echo "Compression: disabled"

exec ros2 bag record \
  --output "${BAG_PATH}" \
  --compression-mode none \
  --qos-profile-overrides-path "${QOS_OVERRIDES_FILE}" \
  --topics \
  "${TOPICS[@]}"
