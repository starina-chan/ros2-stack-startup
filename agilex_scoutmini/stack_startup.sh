#!/bin/bash

export ROS_DOMAIN_ID=3
ROBOT_WS_PATH="$HOME/scout_ws"

source "/opt/ros/humble/setup.bash"
source "$ROBOT_WS_PATH/install/setup.bash"

echo "Starting bridge launch file"
ros2 launch scout_bringup rosbridge.launch.py &
sleep 5

echo "Starting nav launch file"
ros2 launch scout_bringup navigation.launch.py
