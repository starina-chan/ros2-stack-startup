#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

sudo install -o root -g root -m 755 stack_startup.sh /usr/local/bin/
sudo install -o root -g root -m 644 ../stack_startup@.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable "stack_startup@$USER"
sudo systemctl restart "stack_startup@$USER"

sudo install -o root -g root -m 644 80-can-bringup.network /etc/systemd/network/
sudo systemctl enable --now systemd-networkd
sudo networkctl reload
