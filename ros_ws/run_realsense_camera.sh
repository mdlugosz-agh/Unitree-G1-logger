#!/usr/bin/env bash
set -eo pipefail

if [[ ! -f /.dockerenv ]]; then
  echo "This script must be run from inside the Unitree Docker container." >&2
  echo "Start the container with ./docker/run.sh and run the script there." >&2
  exit 1
fi

ROS_DISTRO="${ROS_DISTRO:-jazzy}"

source "/opt/ros/${ROS_DISTRO}/setup.bash"

if [[ -f /opt/ros_ws/install/setup.bash ]]; then
  source /opt/ros_ws/install/setup.bash
elif [[ -f /workspace/ros_ws/install/setup.bash ]]; then
  source /workspace/ros_ws/install/setup.bash
fi

exec ros2 run realsense2_camera realsense2_camera_node "$@"
