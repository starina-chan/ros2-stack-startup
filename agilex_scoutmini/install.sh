#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

sudo cp stack_startup.sh /usr/local/bin/stack_startup.sh
sudo cp ../stack_startup@.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now "stack_startup@$USER"

sudo cp 80-can-bringup.network /etc/systemd/network/
sudo systemctl enable --now systemd-networkd
sudo networkctl reload
