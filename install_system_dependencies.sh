#!/bin/bash
##############################################################################
# Setup Script: Install System Dependencies for RADI Deployment
##############################################################################

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Installing System Dependencies${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    echo -e "${RED}Please run as normal user, not root${NC}"
    echo "The script will use sudo when needed"
    exit 1
fi

echo -e "${YELLOW}Step 1: Updating package lists...${NC}"
sudo apt update

echo ""
echo -e "${YELLOW}Step 2: Installing gz_ros2_control...${NC}"
sudo apt install -y ros-humble-gz-ros2-control

echo ""
echo -e "${YELLOW}Step 3: Installing other ROS2 Gazebo packages...${NC}"
sudo apt install -y \
    ros-humble-ros-gz \
    ros-humble-ros-gz-sim \
    ros-humble-ros-gz-bridge \
    ros-humble-ros-gz-interfaces

echo ""
echo -e "${YELLOW}Step 4: Installing MoveIt2 (if not present)...${NC}"
sudo apt install -y \
    ros-humble-moveit \
    ros-humble-moveit-ros-planning-interface \
    ros-humble-moveit-planners-ompl

echo ""
echo -e "${YELLOW}Step 5: Installing controller packages...${NC}"
sudo apt install -y \
    ros-humble-ros2-control \
    ros-humble-ros2-controllers \
    ros-humble-joint-state-publisher \
    ros-humble-joint-trajectory-controller \
    ros-humble-gripper-controllers

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}✓ Installation Complete${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

echo -e "${YELLOW}Verifying installation...${NC}"
source /opt/ros/humble/setup.bash

# Verify gz_ros2_control
if ros2 pkg prefix gz_ros2_control > /dev/null 2>&1; then
    echo -e "${GREEN}✓ gz_ros2_control installed${NC}"
else
    echo -e "${RED}✗ gz_ros2_control installation failed${NC}"
    exit 1
fi

# Verify other packages
PACKAGES=(
    "ros_gz_sim"
    "ros_gz_bridge"
    "moveit_ros_planning_interface"
    "joint_trajectory_controller"
)

for pkg in "${PACKAGES[@]}"; do
    if ros2 pkg prefix "$pkg" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ $pkg installed${NC}"
    else
        echo -e "${RED}✗ $pkg not found${NC}"
    fi
done

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Ready for Testing${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Now you can test with:"
echo "  ./test_system_only.sh"
echo ""
echo "This will use system packages only (no local builds)"
