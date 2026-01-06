#!/bin/bash
##############################################################################
# Test with System Packages Only (No Local gz_ros2_control)
# This simulates RADI environment
##############################################################################

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}========================================${NC}"
echo -e "${YELLOW}Testing with System Packages Only${NC}"
echo -e "${YELLOW}(Simulates RADI environment)${NC}"
echo -e "${YELLOW}========================================${NC}"
echo ""

# Source ONLY system ROS2 and our packages
source /opt/ros/humble/setup.bash
source /home/anish/ur5_sim8/RoboticsInfrastructure/CustomRobots/install/setup.bash
source /home/anish/ur5_sim8/RoboticsInfrastructure/install/setup.bash

# Check if gz_ros2_control is available
echo -e "${YELLOW}Checking gz_ros2_control availability...${NC}"
if ros2 pkg prefix gz_ros2_control > /dev/null 2>&1; then
    GZ_CONTROL_PATH=$(ros2 pkg prefix gz_ros2_control)
    echo -e "${GREEN}✓ gz_ros2_control found at: $GZ_CONTROL_PATH${NC}"
else
    echo -e "${RED}✗ gz_ros2_control NOT FOUND in system${NC}"
    echo -e "${YELLOW}Install it with:${NC}"
    echo -e "  sudo apt update"
    echo -e "  sudo apt install ros-humble-gz-ros2-control"
    exit 1
fi

echo ""
echo -e "${YELLOW}Package Check:${NC}"
echo "  custom_robots: $(ros2 pkg prefix custom_robots 2>/dev/null || echo 'NOT FOUND')"
echo "  robotics_infrastructure: $(ros2 pkg prefix robotics_infrastructure 2>/dev/null || echo 'NOT FOUND')"
echo "  gz_ros2_control: $GZ_CONTROL_PATH"
echo ""

echo -e "${GREEN}Launching Pick & Place Harmonic...${NC}"
echo ""
ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py
