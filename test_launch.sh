#!/bin/bash
# Test script for Pick & Place Harmonic launch

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}Testing Pick & Place Harmonic Launch${NC}"
echo ""

# Source ROS2 Humble
source /opt/ros/humble/setup.bash

# Source your ROS2 workspace (contains gz_ros2_control)
echo -e "${YELLOW}Sourcing ROS2 workspace...${NC}"
source /home/anish/ur5_sim8/ROS2_pick_and_place_UR5/install/setup.bash

# Source CustomRobots (contains custom_robots package)
echo -e "${YELLOW}Sourcing CustomRobots...${NC}"
source /home/anish/ur5_sim8/RoboticsInfrastructure/CustomRobots/install/setup.bash

# Source RoboticsInfrastructure
echo -e "${YELLOW}Sourcing RoboticsInfrastructure...${NC}"
source /home/anish/ur5_sim8/RoboticsInfrastructure/install/setup.bash

# Check packages
echo -e "${YELLOW}Checking packages...${NC}"
echo "custom_robots: $(ros2 pkg prefix custom_robots 2>/dev/null || echo 'NOT FOUND')"
echo "robotics_infrastructure: $(ros2 pkg prefix robotics_infrastructure 2>/dev/null || echo 'NOT FOUND')"
echo "gz_ros2_control: $(ros2 pkg prefix gz_ros2_control 2>/dev/null || echo 'NOT FOUND')"

echo ""
echo -e "${GREEN}Launching Pick & Place Harmonic...${NC}"
echo ""

# Launch
ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py
