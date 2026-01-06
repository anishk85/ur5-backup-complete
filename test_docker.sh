#!/bin/bash
##############################################################################
# Docker Test Script for Pick & Place Harmonic
##############################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Pick & Place Harmonic - Docker Test${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}Error: Docker is not running${NC}"
    exit 1
fi

# Build Docker image
echo -e "${YELLOW}Step 1: Building Docker image...${NC}"
docker build -f Dockerfile.test_pickplace -t pickplace_test:latest .
echo -e "${GREEN}✓ Image built${NC}"
echo ""

# Enable X11 forwarding
echo -e "${YELLOW}Step 2: Enabling X11 forwarding...${NC}"
xhost +local:docker
echo -e "${GREEN}✓ X11 enabled${NC}"
echo ""

# Check for GPU
if [ -d "/dev/dri" ]; then
    GPU_ARGS="--device=/dev/dri:/dev/dri"
    echo -e "${GREEN}✓ GPU support enabled${NC}"
else
    GPU_ARGS=""
    echo -e "${YELLOW}! No GPU detected, running in CPU mode${NC}"
fi

echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Starting Docker Container${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "${YELLOW}Container will start with your workspace mounted${NC}"
echo -e "${YELLOW}Build and test commands:${NC}"
echo ""
echo -e "  ${GREEN}# Build RoboticsInfrastructure${NC}"
echo -e "  cd /workspace/RoboticsInfrastructure"
echo -e "  colcon build --packages-select robotics_infrastructure"
echo ""
echo -e "  ${GREEN}# Build gz_ros2_control${NC}"
echo -e "  cd /workspace/ROS2_pick_and_place_UR5"
echo -e "  colcon build --packages-select gz_ros2_control"
echo ""
echo -e "  ${GREEN}# Source and test${NC}"
echo -e "  source /entrypoint.sh"
echo -e "  ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py"
echo ""
echo -e "${BLUE}========================================${NC}"
echo ""

# Run container
docker run -it --rm \
    --name pickplace_test \
    --network=host \
    -e DISPLAY=$DISPLAY \
    -e QT_X11_NO_MITSHM=1 \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    -v $(pwd):/workspace \
    $GPU_ARGS \
    pickplace_test:latest

# Cleanup X11
xhost -local:docker
echo ""
echo -e "${GREEN}Container exited${NC}"
