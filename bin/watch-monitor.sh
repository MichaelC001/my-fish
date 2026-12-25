#!/usr/bin/env bash

udevadm monitor --udev --subsystem-match=drm | while read -r line; do
    [[ $line == *change* ]] || continue
    # wait for multiple events
    while read -t 3 -r _; do :; done
    # restore only if the monitor is connected
    if grep -qx connected /sys/class/drm/card1-DP-*/status 2>/dev/null; then
        cd ~/.config/xfce4/desktop
        ./restore.sh
    fi
done
