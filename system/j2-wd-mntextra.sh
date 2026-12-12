#!/bin/bash
# 32-bit Waydroid image has no /mnt_extra, but Debian's Waydroid mounts a tmpfs
# there. Add the folder through Waydroid's overlay (kernel now has OVERLAY_FS).
set -x
W=/var/lib/waydroid
waydroid session stop
systemctl stop waydroid-container
sleep 2
sed -i '/^lxc.log/d' $W/lxc/waydroid/config
mkdir -p $W/overlay/mnt_extra
sed -i 's/^mount_overlays = .*/mount_overlays = True/' $W/waydroid.cfg
grep -q '^mount_overlays' $W/waydroid.cfg || sed -i '/^\[waydroid\]/a mount_overlays = True' $W/waydroid.cfg
grep -n mount_overlays $W/waydroid.cfg
ls -la $W/overlay
systemctl start waydroid-container
echo FIX-DONE
