# RADI Docker Dependencies for Pick & Place Harmonic

## 🚨 CRITICAL: gz_ros2_control Issue

Your local workspace has a custom-built `gz_ros2_control`, but **RADI needs the system package**.

### Quick Fix for Local Testing

Install system packages first:
```bash
cd /home/anish/ur5_sim8
./install_system_dependencies.sh
```

Then test with system packages only:
```bash
./test_system_only.sh
```

---

## Required ROS2 Humble Packages

### Core MoveIt2 Dependencies
```bash
# MoveIt2 core packages
ros-humble-moveit
ros-humble-moveit-ros
ros-humble-moveit-ros-planning
ros-humble-moveit-ros-planning-interface
ros-humble-moveit-ros-move-group
ros-humble-moveit-planners
ros-humble-moveit-planners-ompl
ros-humble-moveit-servo
ros-humble-moveit-simple-controller-manager
ros-humble-moveit-configs-utils

# MoveIt2 visualization
ros-humble-moveit-visual-tools
ros-humble-rviz-visual-tools
```

### Gazebo Harmonic + ROS2 Bridge
```bash
# Gazebo Harmonic simulation
ros-humble-ros-gz
ros-humble-ros-gz-sim
ros-humble-ros-gz-bridge
ros-humble-ros-gz-interfaces

# Gazebo ROS2 Control
ros-humble-gz-ros2-control
```

### Robot Control
```bash
# Controllers
ros-humble-ros2-control
ros-humble-ros2-controllers
ros-humble-joint-state-publisher
ros-humble-joint-trajectory-controller
ros-humble-gripper-controllers

# Robot State
ros-humble-robot-state-publisher
```

### UR Robot Support
```bash
# UR description (if using standard packages)
ros-humble-ur-description
ros-humble-ur-client-library

# Or build from source if custom modifications needed
```

### Robotiq Gripper Support
```bash
# If using standard packages
ros-humble-robotiq-description

# Otherwise, custom models are in CustomRobots
```

### Transform & Utilities
```bash
# TF support
ros-humble-tf2-ros
ros-humble-tf2-geometry-msgs

# URDF/Xacro
ros-humble-xacro
ros-humble-urdf

# Launch utilities
ros-humble-launch-ros
ros-humble-launch-yaml
```

### Python Dependencies
```bash
# Python packages
python3-numpy
python3-transforms3d
```

### Additional (from IFRA ros2_SimRealRobotControl)
```bash
# Required for the HAL.py interface
# These might need to be built from source or added as custom packages
# - ros2srrc_execution
# - ros2srrc_data
# - linkattacher_msgs
```

---

## Installation in RADI Dockerfile

Add to the RADI Dockerfile (typically in `scripts/RADI/`):

```dockerfile
# Install MoveIt2 and Gazebo Harmonic dependencies
RUN apt-get update && apt-get install -y \
    ros-humble-moveit \
    ros-humble-moveit-ros-planning-interface \
    ros-humble-moveit-planners-ompl \
    ros-humble-ros-gz-sim \
    ros-humble-ros-gz-bridge \
    ros-humble-gz-ros2-control \
    ros-humble-joint-trajectory-controller \
    ros-humble-gripper-controllers \
    ros-humble-robot-state-publisher \
    ros-humble-tf2-ros \
    ros-humble-xacro \
    && rm -rf /var/lib/apt/lists/*
```

---

## Custom Packages to Include

If IFRA packages (ros2srrc) are not available in ROS repos, you'll need to:

### Option 1: Bundle with RoboticsInfrastructure
Add these packages to the RoboticsInfrastructure and build them:
- `ros2srrc_execution` - Robot execution interface
- `ros2srrc_data` - Custom message definitions
- `linkattacher_msgs` - For gripper attach/detach

### Option 2: Add to RADI Build Process
Clone and build these in the RADI:

```dockerfile
# In RADI Dockerfile
RUN mkdir -p /opt/ros2_ws/src && cd /opt/ros2_ws/src && \
    git clone https://github.com/IFRA-Cranfield/ros2_SimRealRobotControl.git && \
    cd /opt/ros2_ws && \
    . /opt/ros/humble/setup.sh && \
    colcon build --packages-select ros2srrc_execution ros2srrc_data && \
    rm -rf /var/lib/apt/lists/*
```

---

## Gazebo Harmonic Installation

Ensure Gazebo Harmonic (not Gazebo Classic) is installed:

```dockerfile
# Add Gazebo Harmonic repository and install
RUN wget https://packages.osrfoundation.org/gazebo.gpg -O /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] http://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" | tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null && \
    apt-get update && \
    apt-get install -y gz-harmonic && \
    rm -rf /var/lib/apt/lists/*
```

---

## Verification Commands

After RADI build, verify installations:

```bash
# Check MoveIt
ros2 pkg list | grep moveit

# Check Gazebo Harmonic
gz sim --version

# Check ROS-Gazebo bridge
ros2 pkg list | grep ros_gz

# Check controllers
ros2 pkg list | grep controller
```

---

## Environment Variables

The RADI might need these environment variables:

```bash
# Gazebo resource paths
export GZ_SIM_RESOURCE_PATH=/opt/jderobot/CustomRobots:$GZ_SIM_RESOURCE_PATH

# Gazebo plugin paths
export GZ_SIM_SYSTEM_PLUGIN_PATH=/opt/ros/humble/lib:$GZ_SIM_SYSTEM_PLUGIN_PATH

# ROS domain ID (if needed for isolation)
export ROS_DOMAIN_ID=42
```

---

## Current RADI Status

To check what's already in RADI:

1. Look at existing exercises using Gazebo Harmonic (e.g., Follow Line harmonic variants)
2. Check `scripts/RADI/` for Dockerfile
3. Review compose files in `compose_cfg/` for Humble GPU/CPU variants

Many dependencies might already be present if other Harmonic exercises exist!

---

## Testing in RADI

Once dependencies are added:

1. Build RADI image with new dependencies
2. Run RADI container
3. Launch exercise through RA web interface
4. Check logs for missing dependencies
5. Iterate until all dependencies are satisfied

---

## Notes

- **Gazebo Harmonic vs Classic:** Ensure only Harmonic packages are used
- **ROS2 Humble:** All packages must be Humble-compatible
- **GPU Support:** Consider GPU acceleration for Gazebo (ogre2 rendering engine)
- **Resource Limits:** MoveIt + Gazebo can be resource-intensive

---

## Migration Reference

Similar exercises that have been migrated:
- Follow Line (has both Gazebo 11 and Harmonic versions)
- Obstacle Avoidance Harmonic
- Other mobile robot exercises

Check their RADI configurations for examples!
