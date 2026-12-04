# ros2-stack-startup

A set of systemd templates that start your robot's ROS 2 stack at boot with no login, bring up the CAN bus, restart the stack if it crashes, and stop it cleanly.

![When the robot powers on, the CAN bus and network come up, then the startup service runs the robot stack and restarts it if it crashes](docs/images/overview.svg)

Each robot has its own folder of files: `agilex_limo/` for an AgileX LIMO and `agilex_scoutmini/` for an AgileX SCOUT Mini. Copy one and edit it to fit your robot.

| File                                      | Installed to                                  | Purpose                                                                                                              |
| ----------------------------------------- | --------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `stack_startup@.service`                  | `/etc/systemd/system/stack_startup@.service`  | Systemd template service that runs `stack_startup.sh` as the user after the `@` once the network is online           |
| `agilex_limo/stack_startup.sh`            | `/usr/local/bin/stack_startup.sh`             | Shell script that runs your launch files in order (example: LIMO bringup, rosbridge and Nav2)                        |
| `agilex_scoutmini/stack_startup.sh`       | `/usr/local/bin/stack_startup.sh`             | Same for the SCOUT Mini (placeholder: add your launch files)                                                         |
| `agilex_scoutmini/80-can-bringup.network` | `/etc/systemd/network/80-can-bringup.network` | Brings up `can0` at 500 kbit/s at boot and recovers from bus-off after 100 ms (optional, example: AgileX SCOUT Mini) |

## Installation

Installs as a system-wide template service in `/etc/systemd/system`. The user name after the `@` is the user the stack runs as, so it works for any user. Run these from the repo root as the user that owns the ROS 2 workspace, replacing `agilex_limo` with your robot's folder:

```bash
sudo cp agilex_limo/stack_startup.sh /usr/local/bin/stack_startup.sh
sudo cp stack_startup@.service /etc/systemd/system/stack_startup@.service
sudo systemctl daemon-reload
sudo systemctl enable --now stack_startup@$USER
```

### CAN bus (optional)

Only needed if your robot talks over CAN. The file is read by `systemd-networkd`, which is disabled by default on Ubuntu, so enable it too:

```bash
sudo cp agilex_scoutmini/80-can-bringup.network /etc/systemd/network/80-can-bringup.network
sudo systemctl enable --now systemd-networkd
```

`systemd-networkd` only manages interfaces matched by a `.network` file, so it won't interfere with NetworkManager.

`RestartSec=100ms` restarts `can0` automatically 100 ms after it goes bus-off (too many bus errors), so the robot recovers without a reboot.

## Features

- Runs your ROS 2 launch files automatically at boot
- Waits for the network to be online before starting
- Restarts the stack on failure after 5 seconds
- Stops cleanly with `SIGINT`, like pressing Ctrl+C
- Optionally brings up the CAN bus at boot

## Usage

```bash
# check status
systemctl status stack_startup@$USER

# check logs
journalctl -u stack_startup@$USER -f

# restart service
sudo systemctl restart stack_startup@$USER

# start service
sudo systemctl start stack_startup@$USER

# stop service
sudo systemctl stop stack_startup@$USER
```
