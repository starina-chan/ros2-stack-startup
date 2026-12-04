#!/bin/bash

export ROS_DOMAIN_ID=1
ROBOT_WS_PATH="$HOME/agilex_ws"

source "/opt/ros/humble/setup.bash"
source "$ROBOT_WS_PATH/install/setup.bash"

# TODO: add the SCOUT Mini launch files, in order (see agilex_limo/stack_startup.sh)
