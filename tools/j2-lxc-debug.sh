#!/bin/bash
# Start the Waydroid container by hand once, with a full LXC trace log,
# to see why it fails to start. Cleans up afterwards.
W=/var/lib/waydroid
L=/tmp/lxc-trace.log
waydroid session stop >/dev/null 2>&1
systemctl stop waydroid-container
sleep 2
sed -i '/^lxc.log/d' $W/lxc/waydroid/config
grep -n mount_overlays $W/waydroid.cfg
umount -R $W/rootfs 2>/dev/null
mount -o ro $W/images/system.img $W/rootfs || echo "MOUNT system FAILED"
mount -o ro $W/images/vendor.img $W/rootfs/vendor || echo "MOUNT vendor FAILED"
mount -o bind $W/waydroid.prop $W/rootfs/vendor/waydroid.prop || echo "MOUNT prop FAILED"
file $W/rootfs/init $W/rootfs/system/bin/init 2>/dev/null
/usr/lib/waydroid/data/scripts/waydroid-net.sh start >/dev/null 2>&1
rm -f $L
timeout 25 lxc-start -P $W/lxc -n waydroid -F -l TRACE -o $L -- /init > /tmp/lxc-console.log 2>&1
echo "lxc-start exit: $?"
lxc-stop -P $W/lxc -n waydroid -k >/dev/null 2>&1
/usr/lib/waydroid/data/scripts/waydroid-net.sh stop >/dev/null 2>&1
umount -R $W/rootfs 2>/dev/null
systemctl start waydroid-container
echo "=== console ==="; tail -15 /tmp/lxc-console.log
echo "=== errors ==="; grep -E "ERROR|WARN|Failed|failed" $L | tail -30
