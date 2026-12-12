#!/bin/bash
# Waydroid debug: reset Android data, then record the whole first boot
# (Android log + kernel log) to /root/wd-boot-*.log for 4 minutes.
# Run:  systemd-run --unit=j2-wd-capture /bin/bash /root/j2-wd-capture.sh
exec > /root/wd-capture-run.log 2>&1
set -x
waydroid session stop
systemctl stop waydroid-container
sleep 3
rm -rf /root/.local/share/waydroid/data
rm -f /root/wd-boot-logcat.log /root/wd-boot-dmesg.log
dmesg -C
systemctl start waydroid-container
timeout 300 dmesg -w > /root/wd-boot-dmesg.log 2>&1 &
# wait (up to 10 min) until Android's log service is up, then record from the start
for i in $(seq 1 600); do
	[ "$(waydroid shell -- getprop init.svc.logd 2>/dev/null)" = running ] && break
	sleep 1
done
timeout 240 waydroid shell -- logcat -b all > /root/wd-boot-logcat.log 2>&1
ls -la /root/.local/share/waydroid/data /root/.local/share/waydroid/data/user_de >> /root/wd-boot-dmesg.log 2>&1
cp /root/wd-boot-*.log /tmp/ && chmod 644 /tmp/wd-boot-*.log
echo CAPTURE-DONE
