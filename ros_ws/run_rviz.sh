#!/usr/bin/env bash
set -eo pipefail

if [[ ! -f /.dockerenv ]]; then
  echo "This script must be run from inside the Unitree Docker container." >&2
  exit 1
fi

ROS_DISTRO="${ROS_DISTRO:-jazzy}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
RVIZ_CONFIG_FILE="${RVIZ_CONFIG_FILE:-${SCRIPT_DIR}/unitree.rviz}"

if [[ ! -f "${RVIZ_CONFIG_FILE}" ]]; then
  echo "RViz configuration file not found: ${RVIZ_CONFIG_FILE}" >&2
  exit 1
fi

source "/opt/ros/${ROS_DISTRO}/setup.bash"

if [[ -f /opt/ros_ws/install/setup.bash ]]; then
  source /opt/ros_ws/install/setup.bash
elif [[ -f /workspace/ros_ws/install/setup.bash ]]; then
  source /workspace/ros_ws/install/setup.bash
fi

exec ros2 run rviz2 rviz2 -d "${RVIZ_CONFIG_FILE}" "$@"
