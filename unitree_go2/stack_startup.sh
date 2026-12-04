#!/bin/bash

export ROS_DOMAIN_ID=0
ROBOT_WS_PATH="$HOME/go2_ws"

# CycloneDDS
export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp
export CYCLONEDDS_URI="file://$ROBOT_WS_PATH/src/go2_ros2/cyclonedds.xml"

source "/opt/ros/foxy/setup.bash"
source "$ROBOT_WS_PATH/install/setup.bash"

echo "Starting start launch file"
ros2 launch go2_bringup go2_start.launch.py &
sleep 5

echo "Starting bridge launch file"
ros2 launch go2_bringup go2_bridge.launch.py &
sleep 5

echo "Starting nav launch file"
ros2 launch go2_bringup go2_nav.launch.py
