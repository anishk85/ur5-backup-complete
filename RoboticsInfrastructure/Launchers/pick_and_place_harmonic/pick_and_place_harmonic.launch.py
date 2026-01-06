#!/usr/bin/env python3
# Launch file for spawning UR5 with Robotiq gripper in Gazebo Sim (Harmonic)

import os
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, ExecuteProcess, IncludeLaunchDescription, RegisterEventHandler, SetEnvironmentVariable
from launch.conditions import IfCondition
from launch.event_handlers import OnProcessExit
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch.substitutions import Command, FindExecutable, LaunchConfiguration, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.substitutions import FindPackageShare
from ament_index_python.packages import get_package_share_directory
import xacro


def generate_launch_description():
    # Get workspace directory from package share
    # Declare arguments
    declared_arguments = []
    
    declared_arguments.append(
        DeclareLaunchArgument(
            "ur_type",
            default_value="ur5",
            description="Type/series of used UR robot.",
            choices=["ur3", "ur3e", "ur5", "ur5e", "ur10", "ur10e", "ur16e"],
        )
    )
    
    declared_arguments.append(
        DeclareLaunchArgument(
            "prefix",
            default_value='""',
            description="Prefix of the joint names",
        )
    )
    
    declared_arguments.append(
        DeclareLaunchArgument(
            "launch_rviz",
            default_value="false",
            description="Launch RViz?",
        )
    )
    
    declared_arguments.append(
        DeclareLaunchArgument(
            "gz_args",
            default_value="-r empty.sdf", # This will be overridden by spawn_robot.launch.py which sets the world
            description="Arguments for Gazebo",
        )
    )

    # Initialize Arguments
    ur_type = LaunchConfiguration("ur_type")
    prefix = LaunchConfiguration("prefix")
    launch_rviz = LaunchConfiguration("launch_rviz")
    gz_args = LaunchConfiguration("gz_args")

    # Include the spawn_robot launch file
    spawn_robot_launch = IncludeLaunchDescription(
        PythonLaunchDescriptionSource(
            os.path.join(
                get_package_share_directory("robotics_infrastructure"),
                "Launchers",
                "pick_and_place_harmonic",
                "spawn_robot.launch.py"
            )
        ),
        launch_arguments={
            "ur_type": ur_type,
            "prefix": prefix,
            # Arguments specific to spawn_robot.launch.py might be passed here if needed
        }.items(),
    )

    # RViz
    rviz_config_file = os.path.join(
        get_package_share_directory("robotics_infrastructure"),
        "Launchers",
        "visualization",
        "pick_and_place_harmonic_view.rviz"
    )
    
    rviz_node = Node(
        package="rviz2",
        executable="rviz2",
        name="rviz2",
        output="log",
        arguments=["-d", rviz_config_file],
        condition=IfCondition(launch_rviz),
        parameters=[{"use_sim_time": True}],
    )

    nodes = [
        spawn_robot_launch, # This is the IncludeLaunchDescription from previous step
        rviz_node,
    ]

    return LaunchDescription(declared_arguments + nodes)
