#!/usr/bin/env bash
set -eo pipefail

if [[ ! -f /.dockerenv ]]; then
  echo "This script must be run from inside the Unitree Docker container." >&2
  exit 1
fi

ROS_DISTRO="${ROS_DISTRO:-jazzy}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LIVOX_LAUNCH_FILE="${SCRIPT_DIR}/MID360_custom_launch.py"
LIVOX_CONFIG_FILE="${LIVOX_CONFIG_FILE:-${SCRIPT_DIR}/MID360_config.json}"

if [[ ! -f "${LIVOX_LAUNCH_FILE}" ]]; then
  echo "Livox launch file not found: ${LIVOX_LAUNCH_FILE}" >&2
  exit 1
fi

if [[ ! -f "${LIVOX_CONFIG_FILE}" ]]; then
  echo "Livox configuration file not found: ${LIVOX_CONFIG_FILE}" >&2
  exit 1
fi

source "/opt/ros/${ROS_DISTRO}/setup.bash"

if [[ -f /opt/ros_ws/install/setup.bash ]]; then
  source /opt/ros_ws/install/setup.bash
elif [[ -f /workspace/ros_ws/install/setup.bash ]]; then
  source /workspace/ros_ws/install/setup.bash
fi

exec ros2 launch "${LIVOX_LAUNCH_FILE}" \
  "user_config_path:=${LIVOX_CONFIG_FILE}" \
  "$@"
