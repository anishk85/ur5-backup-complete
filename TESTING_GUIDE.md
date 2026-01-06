# Testing Pick & Place in Different Environments

## 🧪 Testing Stages

### Stage 1: Local Testing (Current) ✅

You're here! Testing with your local ROS2 installation.

#### Quick Test Command:
```bash
cd /home/anish/ur5_sim8
chmod +x test_launch.sh
./test_launch.sh
```

Or manually:
```bash
# Source everything in order
source /opt/ros/humble/setup.bash
source /home/anish/ur5_sim8/ROS2_pick_and_place_UR5/install/setup.bash
source /home/anish/ur5_sim8/RoboticsInfrastructure/install/setup.bash

# Test launch
ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py
```

#### What You Need Locally:
- ✅ ROS2 Humble
- ✅ Gazebo Harmonic
- ✅ gz_ros2_control (you have it in ROS2_pick_and_place_UR5)
- ✅ MoveIt2
- ⚠️  IFRA ros2srrc packages (needed for HAL.py, but not for basic launch)

---

### Stage 2: Docker Container Testing 🐳

Testing in a container simulates RADI environment.

#### Option A: Use Your Current Setup in Docker

Create a Dockerfile to test:

```dockerfile
# Dockerfile.test_pickplace
FROM osrf/ros:humble-desktop

# Install dependencies
RUN apt-get update && apt-get install -y \
    ros-humble-moveit \
    ros-humble-moveit-ros-planning-interface \
    ros-humble-moveit-planners-ompl \
    ros-humble-xacro \
    ros-humble-robot-state-publisher \
    ros-humble-joint-trajectory-controller \
    ros-humble-gripper-controllers \
    && rm -rf /var/lib/apt/lists/*

# Install Gazebo Harmonic
RUN wget https://packages.osrfoundation.org/gazebo.gpg -O /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] http://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" | tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null && \
    apt-get update && \
    apt-get install -y \
    gz-harmonic \
    ros-humble-ros-gz \
    ros-humble-ros-gz-sim \
    ros-humble-ros-gz-bridge \
    && rm -rf /var/lib/apt/lists/*

# Create workspace
WORKDIR /workspace

# Copy your files (you'll mount them as volume)
# COPY will be replaced by volume mount for testing

# Setup entrypoint
RUN echo '#!/bin/bash\n\
source /opt/ros/humble/setup.bash\n\
if [ -f /workspace/ROS2_pick_and_place_UR5/install/setup.bash ]; then\n\
    source /workspace/ROS2_pick_and_place_UR5/install/setup.bash\n\
fi\n\
if [ -f /workspace/RoboticsInfrastructure/install/setup.bash ]; then\n\
    source /workspace/RoboticsInfrastructure/install/setup.bash\n\
fi\n\
exec "$@"' > /entrypoint.sh && chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["/bin/bash"]
```

Build and test:
```bash
cd /home/anish/ur5_sim8

# Build the test image
docker build -f Dockerfile.test_pickplace -t pickplace_test:latest .

# Run with X11 forwarding for GUI
xhost +local:docker

docker run -it --rm \
    --name pickplace_test \
    --network=host \
    -e DISPLAY=$DISPLAY \
    -e QT_X11_NO_MITSHM=1 \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    -v $(pwd):/workspace \
    --device=/dev/dri:/dev/dri \
    pickplace_test:latest

# Inside container:
cd /workspace/RoboticsInfrastructure
colcon build --packages-select robotics_infrastructure
cd /workspace/ROS2_pick_and_place_UR5
colcon build --packages-select gz_ros2_control
source /entrypoint.sh
ros2 launch robotics_infrastructure pick_and_place_harmonic.launch.py
```

#### Option B: Build Everything in Docker

```dockerfile
# Dockerfile.full_build
FROM osrf/ros:humble-desktop

# Install all dependencies
RUN apt-get update && apt-get install -y \
    python3-pip \
    python3-colcon-common-extensions \
    ros-humble-moveit \
    ros-humble-moveit-ros-planning-interface \
    ros-humble-moveit-planners-ompl \
    ros-humble-xacro \
    ros-humble-robot-state-publisher \
    ros-humble-joint-trajectory-controller \
    ros-humble-gripper-controllers \
    ros-humble-tf2-ros \
    wget \
    git \
    && rm -rf /var/lib/apt/lists/*

# Install Gazebo Harmonic
RUN wget https://packages.osrfoundation.org/gazebo.gpg -O /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] http://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" | tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null && \
    apt-get update && \
    apt-get install -y \
    gz-harmonic \
    ros-humble-ros-gz \
    ros-humble-ros-gz-sim \
    ros-humble-ros-gz-bridge \
    && rm -rf /var/lib/apt/lists/*

# Create workspace and copy files
WORKDIR /opt/jderobot
COPY RoboticsInfrastructure /opt/jderobot/RoboticsInfrastructure
COPY ROS2_pick_and_place_UR5 /opt/jderobot/ROS2_pick_and_place_UR5

# Build everything
WORKDIR /opt/jderobot/RoboticsInfrastructure
RUN . /opt/ros/humble/setup.sh && colcon build

WORKDIR /opt/jderobot/ROS2_pick_and_place_UR5
RUN . /opt/ros/humble/setup.sh && \
    colcon build --packages-select gz_ros2_control

# Setup environment
RUN echo '#!/bin/bash\n\
source /opt/ros/humble/setup.bash\n\
source /opt/jderobot/ROS2_pick_and_place_UR5/install/setup.bash\n\
source /opt/jderobot/RoboticsInfrastructure/install/setup.bash\n\
exec "$@"' > /entrypoint.sh && chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["/bin/bash"]
```

---

### Stage 3: RADI Integration 🚀

The real RADI integration (for production use in RoboticsAcademy).

#### Steps:

1. **Find RADI Dockerfile**
```bash
# Check these locations
ls -la /home/anish/ur5_sim8/RoboticsAcademy/scripts/RADI/
ls -la /home/anish/ur5_sim8/RoboticsAcademy/compose_cfg/
```

2. **Add Dependencies to RADI**

Look for the Dockerfile or docker-compose configuration and add:

```dockerfile
# In RADI Dockerfile, add to RUN apt-get install section:
RUN apt-get update && apt-get install -y \
    # ... existing packages ...
    ros-humble-moveit \
    ros-humble-moveit-ros-planning-interface \
    ros-humble-moveit-planners-ompl \
    gz-harmonic \
    ros-humble-ros-gz-sim \
    ros-humble-ros-gz-bridge \
    ros-humble-gz-ros2-control \
    && rm -rf /var/lib/apt/lists/*
```

3. **Copy RoboticsInfrastructure**

The RADI build process should:
- Clone/copy RoboticsInfrastructure
- Build it in the image
- Make it available at `/opt/jderobot/`

4. **Build RADI**
```bash
cd /home/anish/ur5_sim8/RoboticsAcademy
# Follow RA build instructions
./scripts/develop_academy.sh -i humble
```

5. **Test in RADI**
- Access RA web interface: http://127.0.0.1:7164
- Navigate to Pick & Place Harmonic exercise
- Launch the exercise
- Check if Gazebo, RViz, and controls work

---

## 🔍 Troubleshooting by Stage

### Local Testing Issues

**"gz_ros2_control not found"**
```bash
# Make sure to source your ROS2 workspace first
source /home/anish/ur5_sim8/ROS2_pick_and_place_UR5/install/setup.bash
```

**"Cannot find model files"**
```bash
# Check if integration script was run
ls -la RoboticsInfrastructure/CustomRobots/pick_and_place_harmonic/moveit_config/
```

**"MoveIt planning fails"**
- Check if MoveIt config files are correct
- Verify SRDF matches URDF
- Check joint limits in controller config

### Docker Testing Issues

**"Cannot connect to X server"**
```bash
xhost +local:docker
export DISPLAY=:0
```

**"GPU acceleration not working"**
```bash
# Add to docker run:
--gpus all \
--device=/dev/dri:/dev/dri
```

**"Permission denied"**
```bash
# Run with current user
docker run --user $(id -u):$(id -g) ...
```

### RADI Issues

**"Exercise not appearing in web interface"**
- Check database entries in `database/exercises/db.sql`
- Verify universe entry in `database/universes.sql`
- Restart RADI

**"Gazebo fails to start"**
- Check Gazebo Harmonic is installed in RADI
- Verify world file paths
- Check resource paths (GZ_SIM_RESOURCE_PATH)

**"Robot not spawning"**
- Check robot model files exist in CustomRobots
- Verify URDF/xacro processing
- Check spawn_robot.launch.py paths

---

## 📊 Testing Checklist

### Local Testing
- [ ] robotics_infrastructure package builds
- [ ] custom_robots package builds
- [ ] Launch file starts without errors
- [ ] Gazebo Harmonic opens
- [ ] Robot spawns correctly
- [ ] MoveIt planning works
- [ ] Controllers load
- [ ] Gripper responds

### Docker Testing
- [ ] Image builds successfully
- [ ] Container starts
- [ ] X11 forwarding works
- [ ] Gazebo displays
- [ ] ROS2 topics available
- [ ] All dependencies present

### RADI Testing
- [ ] Exercise appears in web UI
- [ ] Launcher starts
- [ ] Gazebo viewer works in browser
- [ ] RViz viewer works in browser
- [ ] Console shows output
- [ ] HAL.py functions work
- [ ] Student code executes
- [ ] WebGUI displays correctly

---

## 🎯 Current Status

You are at: **Stage 1 - Local Testing**

**What works:**
- ✅ Package structure created
- ✅ Files integrated
- ✅ Packages build

**What to test:**
- ⏳ Launch file execution
- ⏳ Gazebo spawning
- ⏳ MoveIt functionality

**Next:**
```bash
# Test locally first
./test_launch.sh

# Then move to Docker testing
# Then RADI integration
```

---

## 💡 Tips

1. **Test incrementally**: Don't jump straight to RADI
2. **Check logs**: Use `ros2 launch --debug` for detailed info
3. **Verify paths**: Ensure all `get_package_share_directory()` calls work
4. **Source order matters**: Always source in correct order (ROS2 → dependencies → your packages)
5. **GPU matters**: Gazebo Harmonic performs much better with GPU acceleration

---

Good luck testing! Start with `./test_launch.sh` 🚀
