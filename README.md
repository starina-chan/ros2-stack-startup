# ros2-stack-startup

A set of systemd templates that start your robot's ROS 2 stack at boot with no login, bring up the CAN bus, restart the stack if it crashes, and stop it cleanly.

![When the robot powers on, the CAN bus and network come up, then the startup service runs the robot stack and restarts it if it crashes](docs/images/overview.svg)

Each robot has its own folder of files: `agilex_limo/` for an AgileX LIMO, `agilex_scoutmini/` for an AgileX SCOUT Mini and `unitree_go2/` for a Unitree Go2. Copy one and edit it to fit your robot.

| File                                      | Installed to                                  | Purpose                                                                                                              |
| ----------------------------------------- | --------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `stack_startup@.service`                  | `/etc/systemd/system/stack_startup@.service`  | Systemd template service that runs `stack_startup.sh` as the user after the `@` once the network is online           |
| `agilex_limo/stack_startup.sh`            | `/usr/local/bin/stack_startup.sh`             | Shell script that runs your launch files in order (example: LIMO bringup, rosbridge and Nav2)                        |
| `agilex_scoutmini/stack_startup.sh`       | `/usr/local/bin/stack_startup.sh`             | Same for the SCOUT Mini (example: `scout_bringup` rosbridge, then navigation)                                        |
| `unitree_go2/stack_startup.sh`            | `/usr/local/bin/stack_startup.sh`             | Same for the Go2 on ROS 2 Foxy with CycloneDDS (example: `go2_bringup` start, bridge and navigation)                 |
| `agilex_scoutmini/80-can-bringup.network` | `/etc/systemd/network/80-can-bringup.network` | Brings up `can0` at 500 kbit/s at boot and recovers from bus-off after 100 ms (optional, example: AgileX SCOUT Mini) |

## Installation

Installs as a system-wide template service in `/etc/systemd/system`. The user name after the `@` is the user the stack runs as, so it works for any user. Run your robot's install script as the user that owns the ROS 2 workspace (not with `sudo`, the script asks for it when needed):

```bash
./agilex_limo/install.sh
```

Each `install.sh` is a short list of commands: it installs the robot's `stack_startup.sh` (mode `755`) and the shared `stack_startup@.service` (mode `644`), then enables and (re)starts `stack_startup@$USER`. Installed files are owned by `root`, so only `sudo` can change what runs at boot.

After editing your robot's files, run its `install.sh` again to apply the changes. It restarts the stack, so don't run it while the robot is moving.

The robots are set up with desktop autologin, so the user's desktop session (and PulseAudio) starts when the robot powers on. The stack service itself starts at boot either way.

### CAN bus (optional)

Only needed if your robot talks over CAN, like the SCOUT Mini. `./agilex_scoutmini/install.sh` also installs `80-can-bringup.network` to `/etc/systemd/network/` (mode `644`) and enables `systemd-networkd`, which reads it and is disabled by default on Ubuntu.

`systemd-networkd` only manages interfaces matched by a `.network` file, so it won't interfere with NetworkManager.

`RestartSec=100ms` restarts `can0` automatically 100 ms after it goes bus-off (too many bus errors), so the robot recovers without a reboot.

### Audio (optional)

A system service has no login session, so `agilex_limo/stack_startup.sh` points audio at the user's PulseAudio and waits up to 30 seconds for it. If it isn't ready by then, the stack starts without audio.

## Features

- Installs for your robot with one command: `./<robot>/install.sh`
- Runs your ROS 2 launch files automatically at boot
- Waits for the network to be online before starting
- Restarts the stack on failure after 5 seconds
- Stops cleanly with `SIGINT`, like pressing Ctrl+C
- Optionally brings up the CAN bus at boot
- Plays audio through the user's PulseAudio (example: AgileX LIMO)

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
