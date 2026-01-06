# UR5 Pick & Place Gazebo Harmonic - Integration Guide

## 🎯 Overview

This guide helps you integrate your UR5 + Robotiq Gripper Pick & Place exercise (using ROS2 Humble + Gazebo Harmonic) into the RoboticsAcademy (RA) platform.

## ✅ What's Already Done

Good news! Most infrastructure is already in place:

### In RoboticsAcademy:
- ✅ Exercise folder: `exercises/static/exercises/pick_and_place_harmonic/`
- ✅ Python templates: HAL.py, WebGUI.py, Frequency.py
- ✅ React frontend components
- ✅ Database entry (Exercise ID: 27)

### In RoboticsInfrastructure:
- ✅ CustomRobots folder structure
- ✅ Launcher files (spawn_robot.launch.py, main launch)
- ✅ World file: `pick_and_place_harmonic.world`
- ✅ RViz config: `pick_and_place_harmonic_view.rviz`
- ✅ Database entry (Universe ID: 55)
- ✅ CMakeLists.txt configuration

## 🔧 Integration Steps

### Step 1: Run the Integration Script

I've created an automated script to copy all your assets:

```bash
cd /home/anish/ur5_sim8
./integrate_pick_place.sh
```

This script will:
1. Copy robot models (URDF + meshes)
2. Copy controller configuration
3. Copy world models (warehouse assets)
4. Verify/update world file
5. Copy MoveIt configuration
6. Verify all required files exist

### Step 2: Build RoboticsInfrastructure

After running the integration script:

```bash
cd /home/anish/ur5_sim8/RoboticsInfrastructure
colcon build --packages-select custom_robots robotics_infrastructure
source install/setup.bash
```

### Step 3: Test the Launch File

Test if everything works before Docker integration:

```bash
# Terminal 1: Launch the simulation
ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py

# Terminal 2: Check if MoveIt is running
ros2 topic list | grep move_group

# Terminal 3: Check if robot is spawned
ros2 topic list | grep joint_states
```

Expected topics:
- `/move_group/...` - MoveIt topics
- `/joint_states` - Robot joint states
- `/gripper_controller/...` - Gripper control topics

---

## 📁 File Structure Reference

After integration, your structure should look like:

```
RoboticsInfrastructure/
├── CustomRobots/
│   └── pick_and_place_harmonic/
│       ├── models/
│       │   └── ur5_gripper/
│       │       ├── model.urdf.xacro
│       │       ├── ur.urdf.xacro
│       │       ├── ur_macro.xacro
│       │       ├── ur.ros2_control.xacro
│       │       ├── meshes/           # UR5 & Robotiq meshes
│       │       └── urdf/
│       ├── params/
│       │   └── ur5_gripper.yaml     # Controller config
│       ├── world/
│       │   └── models/              # Warehouse models (conveyor, boxes, etc.)
│       └── moveit_config/
│           ├── config/
│           │   ├── ompl_planning.yaml
│           │   ├── kinematics.yaml
│           │   └── controllers.yaml
│           ├── srdf/
│           │   └── ur5_robotiq.srdf
│           └── rviz/
│               └── moveit.rviz
├── Launchers/
│   └── pick_and_place_harmonic/
│       ├── spawn_robot.launch.py
│       └── pick_and_place_harmonic.launch.py
├── Worlds/
│   └── pick_and_place_harmonic.world
└── Launchers/visualization/
    └── pick_and_place_harmonic_view.rviz
```

---

## 🐳 Phase 2: RADI Docker Integration

Once testing is successful, you'll need to add dependencies to the RADI docker image.

### Required ROS2 Packages:

The RADI needs these packages for your exercise to work:

1. **MoveIt2 Packages:**
   ```
   ros-humble-moveit
   ros-humble-moveit-ros-planning-interface
   ros-humble-moveit-ros-move-group
   ros-humble-moveit-planners-ompl
   ros-humble-moveit-servo
   ```

2. **Gazebo Harmonic + ROS2 Integration:**
   ```
   ros-humble-ros-gz-sim
   ros-humble-ros-gz-bridge
   ros-humble-gz-ros2-control
   ```

3. **UR & Robotiq Packages:**
   ```
   ros-humble-ur-description (if using standard UR packages)
   ros-humble-joint-trajectory-controller
   ros-humble-gripper-controllers
   ```

4. **Additional Dependencies:**
   ```
   ros-humble-xacro
   ros-humble-robot-state-publisher
   ros-humble-tf2-ros
   ```

### Finding the RADI Dockerfile:

Look for the RADI Dockerfile in the RoboticsAcademy repository:
- Check `scripts/RADI/` folder
- Look for files related to Docker or image building

### Adding Dependencies:

You'll need to add these packages to the Dockerfile. Look for existing `apt-get install` or `rosdep install` commands and add the packages listed above.

---

## 📚 Key Files Modified

### Files I Updated for You:

1. **`RoboticsInfrastructure/CustomRobots/CMakeLists.txt`**
   - Added `pick_and_place_harmonic/moveit_config` to installation

2. **`RoboticsInfrastructure/Launchers/pick_and_place_harmonic/spawn_robot.launch.py`**
   - Updated MoveIt config paths to use `custom_robots` package instead of separate `ur5_gripper_moveit_config` package
   - Updated RViz config path

### Files Created:

1. **`integrate_pick_place.sh`** - Automated integration script

---

## 🔍 Verification Checklist

After integration, verify:

### Files Exist:
- [ ] `CustomRobots/pick_and_place_harmonic/models/ur5_gripper/model.urdf.xacro`
- [ ] `CustomRobots/pick_and_place_harmonic/models/ur5_gripper/meshes/` (multiple mesh files)
- [ ] `CustomRobots/pick_and_place_harmonic/params/ur5_gripper.yaml`
- [ ] `CustomRobots/pick_and_place_harmonic/moveit_config/config/ompl_planning.yaml`
- [ ] `CustomRobots/pick_and_place_harmonic/moveit_config/srdf/ur5_robotiq.srdf`
- [ ] `CustomRobots/pick_and_place_harmonic/world/models/` (warehouse models)
- [ ] `Worlds/pick_and_place_harmonic.world`

### Launch Tests:
- [ ] Gazebo Harmonic launches successfully
- [ ] Robot spawns at correct position (x=0, y=0, z=0.9)
- [ ] MoveIt `move_group` node starts without errors
- [ ] Joint states are published
- [ ] Controllers load successfully (joint_trajectory_controller, gripper_controller)
- [ ] RViz displays robot correctly

### Database Entries:
- [ ] Exercise entry exists (ID: 27) in `RoboticsAcademy/database/exercises/db.sql`
- [ ] Universe entry exists (ID: 55) in `RoboticsInfrastructure/database/universes.sql`

---

## 🐛 Troubleshooting

### Problem: "Package 'custom_robots' not found"
**Solution:** Build the RoboticsInfrastructure packages:
```bash
cd RoboticsInfrastructure
colcon build --packages-select custom_robots
source install/setup.bash
```

### Problem: "Cannot find model.urdf.xacro"
**Solution:** Ensure you've run the integration script:
```bash
./integrate_pick_place.sh
```

### Problem: "MoveIt config files not found"
**Solution:** Check if MoveIt config was copied correctly:
```bash
ls -la RoboticsInfrastructure/CustomRobots/pick_and_place_harmonic/moveit_config/
```

### Problem: "Gazebo cannot find warehouse models"
**Solution:** Verify world models are copied:
```bash
ls -la RoboticsInfrastructure/CustomRobots/pick_and_place_harmonic/world/models/
```

### Problem: "Robot appears at wrong height in RViz"
**Solution:** The static transform publisher should handle this. Check if it's running:
```bash
ros2 node list | grep static_transform_publisher
```

---

## 📖 Next Steps

### Immediate:
1. ✅ Run `./integrate_pick_place.sh`
2. ✅ Build RoboticsInfrastructure
3. ✅ Test launch files

### After Successful Testing:
1. Document any custom configurations needed
2. Identify RADI Docker dependencies
3. Update RADI Dockerfile with required packages
4. Test within RADI container
5. Update RA documentation

### Final Integration:
1. Test exercise through RA web interface
2. Verify HAL.py API works with MoveIt2
3. Test gripper attach/detach functionality
4. Validate student solution template
5. Create exercise documentation/tutorials

---

## 🔗 Useful References

- **RA Developer Docs:** `RoboticsAcademy/docs/InstructionsForDevelopers.md`
- **Universe Structure:** `RoboticsInfrastructure/database/universes.sql`
- **Exercise Database:** `RoboticsAcademy/database/exercises/db.sql`
- **HAL.py API:** `RoboticsAcademy/exercises/static/exercises/pick_place/python_template/ros2_humble/HAL.py`

---

## 💡 Tips

1. **Test incrementally:** Launch each component separately first (Gazebo → Robot → Controllers → MoveIt)
2. **Check logs:** Use `--log-level debug` for detailed error messages
3. **Verify paths:** Ensure all file paths use the correct `custom_robots` package share directory
4. **ROS2 environment:** Always source the workspace: `source install/setup.bash`

---

## ✅ Summary

Your integration involves:
- **Phase 1 (Current):** File organization and local testing ← **YOU ARE HERE**
- **Phase 2:** RADI Docker dependencies
- **Phase 3:** Web interface integration
- **Phase 4:** Student testing and documentation

Run `./integrate_pick_place.sh` to begin! 🚀
