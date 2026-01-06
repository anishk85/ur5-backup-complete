#!/bin/bash
##############################################################################
# Integration Script for UR5 Pick & Place Harmonic Exercise
# This script copies all necessary files from your working ROS2 workspace
# to the RoboticsInfrastructure and RoboticsAcademy folders
##############################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}UR5 Pick & Place Harmonic Integration${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Base directories
BASE_DIR="/home/anish/ur5_sim8"
ROS2_WS="$BASE_DIR/ROS2_pick_and_place_UR5"
RI_DIR="$BASE_DIR/RoboticsInfrastructure"
CUSTOM_ROBOTS="$RI_DIR/CustomRobots/pick_and_place_harmonic"

echo -e "${YELLOW}Step 1: Copying Robot Models (URDF & Meshes)${NC}"
echo "Copying from: $ROS2_WS/ur5_gripper_description"
echo "          to: $CUSTOM_ROBOTS/models/ur5_gripper"

# Create directories if they don't exist
mkdir -p "$CUSTOM_ROBOTS/models/ur5_gripper"

# Copy URDF files
echo "  → Copying URDF/xacro files..."
cp -r "$ROS2_WS/ur5_gripper_description/urdf/"* "$CUSTOM_ROBOTS/models/ur5_gripper/" 2>/dev/null || true

# Copy meshes
echo "  → Copying meshes..."
cp -r "$ROS2_WS/ur5_gripper_description/meshes" "$CUSTOM_ROBOTS/models/ur5_gripper/" 2>/dev/null || true

echo -e "${GREEN}✓ Robot models copied${NC}"
echo ""

echo -e "${YELLOW}Step 2: Copying Controller Configuration${NC}"
echo "Copying from: $ROS2_WS/ur5_gripper_description/config"
echo "          to: $CUSTOM_ROBOTS/params"

# Create params directory
mkdir -p "$CUSTOM_ROBOTS/params"

# Check if controller config differs and copy if needed
if ! diff -q "$ROS2_WS/ur5_gripper_description/config/ur5_controllers.yaml" \
     "$CUSTOM_ROBOTS/params/ur5_gripper.yaml" > /dev/null 2>&1; then
    echo "  → Controllers config differs, updating..."
    cp "$ROS2_WS/ur5_gripper_description/config/ur5_controllers.yaml" \
       "$CUSTOM_ROBOTS/params/ur5_gripper.yaml"
    echo -e "${GREEN}✓ Controller config updated${NC}"
else
    echo -e "${GREEN}✓ Controller config already up to date${NC}"
fi
echo ""

echo -e "${YELLOW}Step 3: Copying World Models${NC}"
echo "Copying from: $ROS2_WS/robotiq_description/world/models"
echo "          to: $CUSTOM_ROBOTS/world/models"

# Create world models directory
mkdir -p "$CUSTOM_ROBOTS/world/models"

# Copy all world models
echo "  → Copying warehouse models..."
cp -r "$ROS2_WS/robotiq_description/world/models/"* "$CUSTOM_ROBOTS/world/models/" 2>/dev/null || true

echo -e "${GREEN}✓ World models copied${NC}"
echo ""

echo -e "${YELLOW}Step 4: Verifying World File${NC}"
WORLD_SRC="$ROS2_WS/robotiq_description/world/warehouse_arm_harmonic.world"
WORLD_DST="$RI_DIR/Worlds/pick_and_place_harmonic.world"

if [ -f "$WORLD_SRC" ]; then
    if ! diff -q "$WORLD_SRC" "$WORLD_DST" > /dev/null 2>&1; then
        echo "  → World files differ, updating..."
        cp "$WORLD_SRC" "$WORLD_DST"
        echo -e "${GREEN}✓ World file updated${NC}"
    else
        echo -e "${GREEN}✓ World file already up to date${NC}"
    fi
else
    echo -e "${YELLOW}  ! Source world file not found at $WORLD_SRC${NC}"
fi
echo ""

echo -e "${YELLOW}Step 5: Copying MoveIt Configuration${NC}"
echo "Copying from: $ROS2_WS/ur5_gripper_moveit_config"
echo "          to: $CUSTOM_ROBOTS/moveit_config"

# Create moveit_config directory
mkdir -p "$CUSTOM_ROBOTS/moveit_config"

# Copy MoveIt config directories
echo "  → Copying config files..."
cp -r "$ROS2_WS/ur5_gripper_moveit_config/config" "$CUSTOM_ROBOTS/moveit_config/" 2>/dev/null || true

echo "  → Copying SRDF..."
cp -r "$ROS2_WS/ur5_gripper_moveit_config/srdf" "$CUSTOM_ROBOTS/moveit_config/" 2>/dev/null || true

echo "  → Copying RViz config..."
cp -r "$ROS2_WS/ur5_gripper_moveit_config/rviz" "$CUSTOM_ROBOTS/moveit_config/" 2>/dev/null || true

echo -e "${GREEN}✓ MoveIt configuration copied${NC}"
echo ""

echo -e "${YELLOW}Step 6: Verifying Structure${NC}"
echo "Checking if all required files exist..."

REQUIRED_FILES=(
    "$CUSTOM_ROBOTS/models/ur5_gripper/model.urdf.xacro"
    "$CUSTOM_ROBOTS/params/ur5_gripper.yaml"
    "$CUSTOM_ROBOTS/moveit_config/config/ompl_planning.yaml"
    "$CUSTOM_ROBOTS/moveit_config/config/kinematics.yaml"
    "$CUSTOM_ROBOTS/moveit_config/srdf/ur5_robotiq.srdf"
    "$RI_DIR/Worlds/pick_and_place_harmonic.world"
    "$RI_DIR/Launchers/pick_and_place_harmonic/spawn_robot.launch.py"
    "$RI_DIR/Launchers/pick_and_place_harmonic/pick_and_place_harmonic.launch.py"
)

ALL_GOOD=true
for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo -e "  ${GREEN}✓${NC} $(basename $file)"
    else
        echo -e "  ${RED}✗${NC} $(basename $file) - MISSING"
        ALL_GOOD=false
    fi
done
echo ""

if [ "$ALL_GOOD" = true ]; then
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}✓ Integration Complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "Next steps:"
    echo "1. Build RoboticsInfrastructure:"
    echo "   cd $RI_DIR"
    echo "   colcon build --packages-select custom_robots robotics_infrastructure"
    echo ""
    echo "2. Test the launch file:"
    echo "   source $RI_DIR/install/setup.bash"
    echo "   ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py"
    echo ""
    echo "3. If testing works, proceed to RADI docker integration"
else
    echo -e "${RED}========================================${NC}"
    echo -e "${RED}! Some files are missing${NC}"
    echo -e "${RED}========================================${NC}"
    echo "Please check the missing files listed above."
    exit 1
fi
