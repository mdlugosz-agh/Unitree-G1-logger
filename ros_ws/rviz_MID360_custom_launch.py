#!/usr/bin/env python3

import os

from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node


PACKAGE_NAME = 'livox_ros_driver2'
PACKAGE_SHARE_DIRECTORY = get_package_share_directory(PACKAGE_NAME)

DEFAULT_CONFIG_PATH = os.path.join(
    PACKAGE_SHARE_DIRECTORY,
    'config',
    'MID360_config.json',
)

RVIZ_CONFIG_PATH = os.path.join(
    PACKAGE_SHARE_DIRECTORY,
    'config',
    'display_point_cloud_ROS2.rviz',
)


def generate_launch_description():
    user_config_path = LaunchConfiguration('user_config_path')

    livox_ros2_params = [
        {'xfer_format': 0},
        {'multi_topic': 0},
        {'data_src': 0},
        {'publish_freq': 10.0},
        {'output_data_type': 0},
        {'frame_id': 'livox_frame'},
        {'lvx_file_path': '/home/livox/livox_test.lvx'},
        {'user_config_path': user_config_path},
        {'cmdline_input_bd_code': 'livox0000000001'},
    ]

    livox_driver = Node(
        package=PACKAGE_NAME,
        executable='livox_ros_driver2_node',
        name='livox_lidar_publisher',
        output='screen',
        parameters=livox_ros2_params,
    )

    livox_rviz = Node(
        package='rviz2',
        executable='rviz2',
        output='screen',
        arguments=['--display-config', RVIZ_CONFIG_PATH],
    )

    return LaunchDescription([
        DeclareLaunchArgument(
            'user_config_path',
            default_value=DEFAULT_CONFIG_PATH,
            description='Path to the Livox JSON configuration file',
        ),
        livox_driver,
        livox_rviz,
    ])
