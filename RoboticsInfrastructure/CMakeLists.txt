cmake_minimum_required(VERSION 3.8)
project(robotics_infrastructure)

# Default to C++14
if(NOT CMAKE_CXX_STANDARD)
  set(CMAKE_CXX_STANDARD 14)
endif()

if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()

# Find dependencies
find_package(ament_cmake REQUIRED)

# Install launch files
install(DIRECTORY Launchers/
  DESTINATION share/${PROJECT_NAME}/Launchers
  FILES_MATCHING PATTERN "*.py"
  PATTERN "robots" EXCLUDE
  PATTERN "sim_config" EXCLUDE
)

# Install world files
install(DIRECTORY Worlds/
  DESTINATION share/${PROJECT_NAME}/Worlds
  FILES_MATCHING PATTERN "*.world"
)

# Install visualization configs
install(DIRECTORY Launchers/visualization/
  DESTINATION share/${PROJECT_NAME}/Launchers/visualization
  FILES_MATCHING PATTERN "*.rviz" PATTERN "*.config"
)

if(BUILD_TESTING)
  find_package(ament_lint_auto REQUIRED)
  ament_lint_auto_find_test_dependencies()
endif()

ament_package()
