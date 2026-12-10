FROM ros:jazzy-ros-base

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG LIVox_REPOSITORY=https://github.com/livox-SDK/livox_ros_driver2.git
ARG LIVox_BRANCH=master
ARG LIVOX_SDK_REPOSITORY=https://github.com/Livox-SDK/Livox-SDK2.git
ARG LIVOX_SDK_BRANCH=master
ARG REALSENSE_REPOSITORY=https://github.com/realsenseai/realsense-ros.git
ARG REALSENSE_BRANCH=ros2-master

ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DISTRO=jazzy
ENV ROS_WS=/opt/ros_ws

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    bash-completion \
    ca-certificates \
    cmake \
    curl \
    git \
    gnupg2 \
    libssl-dev \
    python3-colcon-common-extensions \
    python3-argcomplete \
    python3-rosdep \
    python3-vcstool \
    ros-jazzy-image-transport-plugins \
    ros-jazzy-rviz2 \
    ros-jazzy-rviz-default-plugins \
    ros-jazzy-rqt-image-view \
    udev \
    usbutils \
    v4l-utils \
    iputils-ping \
    vim \
    nano
    #\
    #&& rm -rf /var/lib/apt/lists/*

# librealsense is provided by RealSense AI's repository and is a runtime/build
# dependency of realsense-ros. The old librealsense.intel.com endpoint no longer
# resolves reliably, so use the current repository and key published upstream.
RUN install -d -m 0755 /etc/apt/keyrings \
    && curl -fsSL https://librealsense.realsenseai.com/Debian/librealsenseai.asc \
       | gpg --dearmor -o /etc/apt/keyrings/librealsenseai.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/librealsenseai.gpg] https://librealsense.realsenseai.com/Debian/apt-repo noble main" \
       > /etc/apt/sources.list.d/librealsense.list \
    && apt-get update \
    # librealsense2-utils provides the realsense-viewer GUI application.
    && apt-get install -y --no-install-recommends \
       librealsense2-dev \
       librealsense2-utils \
    && command -v realsense-viewer 
    #\
    #&& rm -rf /var/lib/apt/lists/*

RUN mkdir -p "${ROS_WS}/src" \
    && git clone --depth 1 --branch "${LIVox_BRANCH}" "${LIVox_REPOSITORY}" "${ROS_WS}/src/livox_ros_driver2" \
    && git clone --depth 1 --branch "${REALSENSE_BRANCH}" "${REALSENSE_REPOSITORY}" "${ROS_WS}/src/realsense-ros" \
    && cp "${ROS_WS}/src/livox_ros_driver2/package_ROS2.xml" "${ROS_WS}/src/livox_ros_driver2/package.xml" \
    && git clone --depth 1 --branch "${LIVOX_SDK_BRANCH}" "${LIVOX_SDK_REPOSITORY}" /tmp/Livox-SDK2 \
    && cmake -S /tmp/Livox-SDK2 -B /tmp/Livox-SDK2/build -DCMAKE_BUILD_TYPE=Release \
    && cmake --build /tmp/Livox-SDK2/build --parallel \
    && cmake --install /tmp/Livox-SDK2/build \
    && ldconfig 
    #\
    #&& rm -rf /tmp/Livox-SDK2

RUN rosdep init 2>/dev/null || true \
    && rosdep update \
    && apt-get update \
    && source /opt/ros/${ROS_DISTRO}/setup.bash \
    && rosdep install --from-paths "${ROS_WS}/src" --ignore-src --rosdistro "${ROS_DISTRO}" -r -y \
       --skip-keys="librealsense2" \
    && cd "${ROS_WS}" \
    && colcon build --base-paths src --symlink-install \
       --cmake-args -DCMAKE_BUILD_TYPE=Release -DROS_EDITION=ROS2 -DDISTRO_ROS=jazzy 
    #\
    #&& rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

WORKDIR ${ROS_WS}
ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]
