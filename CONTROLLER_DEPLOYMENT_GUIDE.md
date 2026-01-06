# gz_ros2_control & Controller Loading Issues

## Problem 1: Controllers Not Loading (Current)

### Diagnosis
Check if controllers are loaded:
```bash
ros2 control list_controllers
ros2 topic list | grep controller
```

### Common Causes:

#### 1. gz_ros2_control Plugin Not in URDF
The robot URDF needs the gz_ros2_control plugin. Check your URDF has:
```xml
<gazebo>
  <plugin filename="gz_ros2_control-system" name="gz_ros2_control::GazeboSimROS2ControlPlugin">
    <parameters>$(find custom_robots)/params/ur5_gripper.yaml</parameters>
  </plugin>
</gazebo>
```

#### 2. Controller Manager Not Starting
Check if controller_manager is running:
```bash
ros2 node list | grep controller_manager
```

#### 3. Timing Issues
Controllers spawn after robot, but robot might not be ready. The launch file uses `RegisterEventHandler` to wait.

---

## Problem 2: RADI Deployment

### Issue: Local gz_ros2_control Won't Work in RADI

Your `ROS2_pick_and_place_UR5/gz_ros2_control` is a local build. RADI needs the **system package**.

### Solution: Use System gz_ros2_control

#### Option A: Install from ROS2 Humble (Recommended)

The official ROS2 Humble has gz_ros2_control for Gazebo Garden/Harmonic:

```bash
sudo apt update
sudo apt install ros-humble-gz-ros2-control
```

Test if it works:
```bash
# DON'T source your local workspace
source /opt/ros/humble/setup.bash
source /home/anish/ur5_sim8/RoboticsInfrastructure/CustomRobots/install/setup.bash
source /home/anish/ur5_sim8/RoboticsInfrastructure/install/setup.bash

# Check package
ros2 pkg prefix gz_ros2_control

# Test launch
ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py
```

#### Option B: Build gz_ros2_control in CustomRobots

If system package doesn't work, add gz_ros2_control to CustomRobots:

```bash
cd /home/anish/ur5_sim8/RoboticsInfrastructure/CustomRobots

# Option 1: Copy from your workspace
cp -r /home/anish/ur5_sim8/ROS2_pick_and_place_UR5/gz_ros2_control .

# Build it
colcon build --packages-select gz_ros2_control

# Then it will be in CustomRobots/install
```

---

## Problem 3: Controller Loading Sequence

The launch file has this sequence:
1. Start Gazebo
2. Spawn robot
3. Load joint_state_broadcaster (after robot spawns)
4. Load joint_trajectory_controller (after broadcaster)
5. Load gripper_controller (after trajectory controller)
6. Start MoveIt (5s delay)

### Check Each Step:

```bash
# 1. Is Gazebo running?
gz topic -l

# 2. Is robot spawned?
gz model -l

# 3. Is controller_manager alive?
ros2 node list | grep controller_manager

# 4. Are controllers loaded?
ros2 control list_controllers

# 5. Can you see joint states?
ros2 topic echo /joint_states --once
```

---

## Fix: Update Test Script for System Package

Create a version that uses system gz_ros2_control:

```bash
#!/bin/bash
# Test with system packages only

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}Testing with System Packages${NC}"

# Source ROS2 Humble (includes gz_ros2_control)
source /opt/ros/humble/setup.bash

# Source CustomRobots
source /home/anish/ur5_sim8/RoboticsInfrastructure/CustomRobots/install/setup.bash

# Source RoboticsInfrastructure
source /home/anish/ur5_sim8/RoboticsInfrastructure/install/setup.bash

# Check packages
echo -e "${YELLOW}Packages:${NC}"
ros2 pkg list | grep -E "(custom_robots|robotics_infrastructure|gz_ros2_control)"

echo -e "${GREEN}Launching...${NC}"
ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py
```

---

## For RADI Deployment

### 1. Add gz_ros2_control to RADI Dockerfile

```dockerfile
# In RADI Dockerfile
RUN apt-get update && apt-get install -y \
    ros-humble-gz-ros2-control \
    ros-humble-ros-gz-sim \
    ros-humble-ros-gz-bridge \
    # ... other packages
    && rm -rf /var/lib/apt/lists/*
```

### 2. Verify URDF Plugin Reference

Make sure your URDF uses the right plugin name. Check:
```bash
grep -r "gz_ros2_control" /home/anish/ur5_sim8/RoboticsInfrastructure/CustomRobots/pick_and_place_harmonic/models/
```

The plugin should be referenced as:
```xml
<plugin filename="gz_ros2_control-system" name="gz_ros2_control::GazeboSimROS2ControlPlugin">
```

### 3. Controller Configuration

Verify controller config is correct:
```bash
cat /home/anish/ur5_sim8/RoboticsInfrastructure/CustomRobots/pick_and_place_harmonic/params/ur5_gripper.yaml
```

Should have:
- `controller_manager` node
- `joint_state_broadcaster`
- `joint_trajectory_controller`
- `gripper_controller`

---

## Quick Fix Commands

### Test with System Package
```bash
cd /home/anish/ur5_sim8

# Create test script without local gz_ros2_control
cat > test_system.sh << 'EOF'
#!/bin/bash
source /opt/ros/humble/setup.bash
source RoboticsInfrastructure/CustomRobots/install/setup.bash
source RoboticsInfrastructure/install/setup.bash
ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py
EOF

chmod +x test_system.sh
./test_system.sh
```

### Debug Controllers
```bash
# In another terminal while running
source /opt/ros/humble/setup.bash

# Check controller manager
ros2 node info /controller_manager

# List hardware interfaces
ros2 control list_hardware_interfaces

# Check controller status
ros2 control list_controllers
```

---

## Expected Output (Working)

When controllers load correctly, you should see:
```
[spawner-X]: [INFO] Loaded joint_state_broadcaster
[spawner-Y]: [INFO] Configured and activated joint_trajectory_controller
[spawner-Z]: [INFO] Configured and activated gripper_controller
```

And:
```bash
$ ros2 control list_controllers
joint_state_broadcaster[joint_state_broadcaster/JointStateBroadcaster] active
joint_trajectory_controller[joint_trajectory_controller/JointTrajectoryController] active
gripper_controller[position_controllers/GripperActionController] active
```

---

## Summary

### For Local Testing:
1. Try system `gz_ros2_control`: `sudo apt install ros-humble-gz-ros2-control`
2. Test without your local workspace
3. Debug with `ros2 control` commands

### For RADI Deployment:
1. Add `ros-humble-gz-ros2-control` to RADI Dockerfile
2. Ensure CustomRobots package is built in RADI
3. URDF must reference plugin correctly
4. Controllers config must be accessible

### Key Point:
**RADI will use system packages, not your local builds!** Always test with system packages before deploying.
cd /home/anish/ur5_sim8/RoboticsAcademy && bash scripts/develop_academy.sh -i humble