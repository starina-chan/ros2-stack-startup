#!/bin/bash

export ROS_DOMAIN_ID=1
ROBOT_WS_PATH="$HOME/agilex_ws"

# Audio fix
# A system service has no login session, so point audio clients at the user's PulseAudio
export XDG_RUNTIME_DIR="/run/user/$UID"
PULSE_SOCKET="$XDG_RUNTIME_DIR/pulse/native"
PULSE_WAIT_SEC=30

echo "Waiting for PulseAudio socket"
for _ in $(seq "$PULSE_WAIT_SEC"); do
  [ -S "$PULSE_SOCKET" ] && break
  sleep 1
done
[ -S "$PULSE_SOCKET" ] || echo "PulseAudio not ready after ${PULSE_WAIT_SEC}s, starting without audio"

source "/opt/ros/humble/setup.bash"
source "$ROBOT_WS_PATH/install/setup.bash"

echo "Starting start launch file"
ros2 launch limo_bringup limo_start.launch.py &
sleep 5

echo "Starting bridge launch file"
ros2 launch limo_bringup rosbridge.launch.py &
sleep 5

echo "Starting nav launch file"
ros2 launch limo_bringup limo_nav2_diff.launch.py
