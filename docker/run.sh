#!/usr/bin/env bash
set -euo pipefail

xhost +local:docker

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="${IMAGE_NAME:-unitree-g1-ros2:jazzy}"
CONTAINER_NAME="${CONTAINER_NAME:-unitree-g1-ros2}"
DATA_DIR="${SCRIPT_DIR}/../data"
LIBREALSENSE_DIR="${SCRIPT_DIR}/../librealsense"
ROS_WS_DIR="${SCRIPT_DIR}/../ros_ws"
XAUTHORITY_FILE="${XAUTHORITY:-${HOME}/.Xauthority}"
HOST_UID="$(id -u)"
HOST_GID="$(id -g)"

XAUTHORITY_ARGS=()
if [[ -f "${XAUTHORITY_FILE}" ]]; then
  XAUTHORITY_ARGS=(
    --env XAUTHORITY=/tmp/.docker.xauthority
    --volume "${XAUTHORITY_FILE}:/tmp/.docker.xauthority:ro"
  )
fi

if ! docker image inspect "${IMAGE_NAME}" >/dev/null 2>&1; then
  echo "Image ${IMAGE_NAME} does not exist. Run ${SCRIPT_DIR}/build.sh first." >&2
  exit 1
fi

# --privileged exposes host devices (USB, serial, cameras, network interfaces).
# Host networking is important for ROS 2 DDS discovery and robot/sensor traffic.
# The container stays alive in the background; use docker exec to open a shell.
setup_realsense_udev_rules() {
  local setup_script="${LIBREALSENSE_DIR}/scripts/setup_udev_rules.sh"

  if [[ ! -x "${setup_script}" ]]; then
    echo "RealSense udev setup script was not found or is not executable at ${setup_script}." >&2
    return 1
  fi

  echo "Installing RealSense udev rules on the host..."
  (
    cd "${LIBREALSENSE_DIR}"
    ./scripts/setup_udev_rules.sh
  )
}

run_realsense_setup() {
  if ! setup_realsense_udev_rules; then
    echo "Warning: RealSense udev setup failed; opening the container shell anyway." >&2
  fi
}

open_shell() {
  exec docker exec -it --user "${HOST_UID}:${HOST_GID}" \
    --env XDG_RUNTIME_DIR="/tmp/runtime-${HOST_UID}" \
    --env HOME=/workspace/ros_ws "${CONTAINER_NAME}" \
    bash -lc '
      mkdir -p "${XDG_RUNTIME_DIR}"
      chmod 700 "${XDG_RUNTIME_DIR}"
      rc_file="$(mktemp)"
      printf "%s\n" \
        "[[ -f ~/.bashrc ]] && source ~/.bashrc" \
        "source /opt/ros/jazzy/setup.bash" \
        "if [[ -f /opt/ros_ws/install/setup.bash ]]; then source /opt/ros_ws/install/setup.bash; fi" \
        "if [[ -f /usr/share/colcon_argcomplete/hook/colcon-argcomplete.bash ]]; then source /usr/share/colcon_argcomplete/hook/colcon-argcomplete.bash; fi" \
        "if command -v register-python-argcomplete3 >/dev/null 2>&1; then eval \"\$(register-python-argcomplete3 ros2)\"; elif command -v register-python-argcomplete >/dev/null 2>&1; then eval \"\$(register-python-argcomplete ros2)\"; fi" \
        > "${rc_file}"
      exec bash --rcfile "${rc_file}" -i
    '
}

if docker container inspect "${CONTAINER_NAME}" >/dev/null 2>&1; then
  if [[ "$(docker inspect --format '{{.State.Running}}' "${CONTAINER_NAME}")" != "true" ]]; then
    echo "Starting existing container ${CONTAINER_NAME}..."
    docker start "${CONTAINER_NAME}" >/dev/null
  else
    echo "Container ${CONTAINER_NAME} is already running."
  fi

  open_shell
fi

CONTAINER_ID="$(docker run -d --rm \
  --name "${CONTAINER_NAME}" \
  --privileged \
  --network host \
  --ipc host \
  --pid host \
  --user "${HOST_UID}:${HOST_GID}" \
  --env HOME=/workspace/ros_ws \
  --env ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-0}" \
  --env RMW_IMPLEMENTATION="${RMW_IMPLEMENTATION:-rmw_fastrtps_cpp}" \
  --env DISPLAY="${DISPLAY:-}" \
  --env XDG_RUNTIME_DIR="/tmp/runtime-${HOST_UID}" \
  --workdir /workspace/ros_ws \
  --volume /dev:/dev \
  --volume /run/udev:/run/udev:ro \
  --volume /tmp/.X11-unix:/tmp/.X11-unix:rw \
  --volume "${SCRIPT_DIR}/../:/workspace/unitree:rw" \
  --volume "${DATA_DIR}:/workspace/unitree/data:rw" \
  --volume "${LIBREALSENSE_DIR}:/workspace/unitree/librealsense:rw" \
  --volume "${ROS_WS_DIR}:/workspace/ros_ws:rw" \
  "${XAUTHORITY_ARGS[@]}" \
  "${IMAGE_NAME}" bash -lc 'mkdir -p "${XDG_RUNTIME_DIR}" && chmod 700 "${XDG_RUNTIME_DIR}" && source /opt/ros/jazzy/setup.bash && source /opt/ros_ws/install/setup.bash && exec tail -f /dev/null')"

echo "Container ${CONTAINER_NAME} started in background (${CONTAINER_ID})."
run_realsense_setup
open_shell
