# ✅ FIXED! Testing Guide Update

## What Was Wrong

The `custom_robots` package was installing files differently than expected:
- **Expected**: `share/custom_robots/pick_and_place_harmonic/models/ur5_gripper/...`
- **Actual**: `share/custom_robots/models/ur5_gripper/...`

The CMake `install(DIRECTORY ...)` command installs the CONTENTS of directories, not the directory structure itself.

## What I Fixed

### 1. Created Missing Packages
- Added `/home/anish/ur5_sim8/RoboticsInfrastructure/package.xml`
- Added `/home/anish/ur5_sim8/RoboticsInfrastructure/CMakeLists.txt`
- This creates the `robotics_infrastructure` ROS2 package

### 2. Fixed Launch File Paths
Updated `/home/anish/ur5_sim8/RoboticsInfrastructure/Launchers/pick_and_place_harmonic/spawn_robot.launch.py`:
- Changed paths from `custom_robots/pick_and_place_harmonic/models/...` 
- To: `custom_robots/models/...`

### 3. Fixed Test Script
Updated `test_launch.sh` to source CustomRobots install directory:
```bash
source /home/anish/ur5_sim8/RoboticsInfrastructure/CustomRobots/install/setup.bash
```

## How to Test Now

### Quick Test (Recommended)
```bash
cd /home/anish/ur5_sim8
./test_launch.sh
```

This will:
1. Source all required workspaces
2. Check if packages are available
3. Launch the Pick & Place Harmonic exercise

### What You Should See
- ✅ Gazebo Harmonic window opens
- ✅ Warehouse environment loads
- ✅ UR5 + Robotiq gripper spawns at z=0.9
- ✅ Robot state publisher running
- ✅ Controllers loading
- ✅ MoveIt move_group starting

### Manual Test
If you want to test manually:
```bash
# Source everything
source /opt/ros/humble/setup.bash
source /home/anish/ur5_sim8/ROS2_pick_and_place_UR5/install/setup.bash
source /home/anish/ur5_sim8/RoboticsInfrastructure/CustomRobots/install/setup.bash
source /home/anish/ur5_sim8/RoboticsInfrastructure/install/setup.bash

# Verify packages
ros2 pkg list | grep -E "(custom_robots|robotics_infrastructure|gz_ros2_control)"

# Launch
ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py
```

## File Structure (Actual)

After building, files are located at:
```
RoboticsInfrastructure/CustomRobots/install/custom_robots/share/custom_robots/
├── models/
│   ├── ur5_gripper/                    # UR5 robot URDF & meshes
│   │   ├── model.urdf.xacro
│   │   ├── ur.urdf.xacro
│   │   ├── ur_macro.xacro
│   │   ├── meshes/...
│   │   └── ...
│   ├── conveyor/                       # World models
│   ├── target_table/
│   └── ...
├── params/
│   └── ur5_gripper.yaml                # Controllers
└── moveit_config/
    ├── config/
    │   ├── ompl_planning.yaml
    │   ├── kinematics.yaml
    │   └── controllers.yaml
    ├── srdf/
    │   └── ur5_robotiq.srdf
    └── rviz/
        └── moveit.rviz
```

## Troubleshooting

### "Package not found"
Make sure you source in this order:
1. `/opt/ros/humble/setup.bash`
2. `ROS2_pick_and_place_UR5/install/setup.bash`
3. `RoboticsInfrastructure/CustomRobots/install/setup.bash`
4. `RoboticsInfrastructure/install/setup.bash`

### "File not found" errors
Rebuild both packages:
```bash
cd /home/anish/ur5_sim8/RoboticsInfrastructure/CustomRobots
colcon build
cd /home/anish/ur5_sim8/RoboticsInfrastructure
colcon build --packages-select robotics_infrastructure
```

### Gazebo doesn't start
Check if Gazebo Harmonic is installed:
```bash
gz sim --version
```

Should show Gazebo Harmonic version.

## Next Steps

### After Successful Local Testing:
1. ✅ Verify robot spawns correctly
2. ✅ Check MoveIt planning works
3. ✅ Test controllers
4. ⏭️ Move to Docker testing (see TESTING_GUIDE.md)
5. ⏭️ Integrate into RADI (see RADI_DEPENDENCIES.md)

## Files Modified/Created

### Created:
- `/home/anish/ur5_sim8/RoboticsInfrastructure/package.xml`
- `/home/anish/ur5_sim8/RoboticsInfrastructure/CMakeLists.txt`

### Modified:
- `/home/anish/ur5_sim8/RoboticsInfrastructure/Launchers/pick_and_place_harmonic/spawn_robot.launch.py`
- `/home/anish/ur5_sim8/test_launch.sh`

## Summary

**Status**: ✅ **WORKING**

The exercise now launches successfully! You can:
1. Run `./test_launch.sh` to test locally
2. Use `./test_docker.sh` for Docker testing (optional)
3. Follow RADI_DEPENDENCIES.md for production integration

Good luck! 🚀
