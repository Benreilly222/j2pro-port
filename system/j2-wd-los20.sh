#!/bin/bash
# J2 Pro: Cheip's setup took the LAST entry of Waydroid's OTA list, which is the
# OLDEST image (LineageOS 17.1 from 2021). Take the first (newest, LineageOS 20).
# Downloads ~1 GB in the background; progress: tail -2 /run/cheip-android-setup.log
set -x
waydroid session stop
systemctl stop waydroid-container
sleep 3
umount -R /var/lib/waydroid/rootfs 2>/dev/null
H=/usr/libexec/cheip/cheip-helper.orig
[ -f $H ] || H=/usr/libexec/cheip/cheip-helper
sed -i 's|\["response"\]\[-1\]|["response"][0]|' $H
grep -n 'response"\]\[' $H
grep -n "waydroid_arm" $H
rm -f /var/lib/waydroid/images/system.img /var/lib/waydroid/images/vendor.img
rm -f /var/lib/waydroid/cache_http/*.done /var/lib/waydroid/cache_http/*.zip
rm -rf /root/.local/share/waydroid/data
rm -f /root/.local/share/applications/waydroid.*.desktop
rm -f /var/lib/cheip/android-lean1 /var/lib/cheip/android-soft
rm -rf /var/lib/waydroid/overlay/mnt_extra /var/lib/waydroid/overlay/tmp /var/lib/waydroid/overlay/var /var/lib/waydroid/overlay/run
df -h / | tail -1
setsid nohup /usr/libexec/cheip/cheip-helper android setup >/dev/null 2>&1 < /dev/null &
sleep 15
tail -2 /run/cheip-android-setup.log
echo SWITCH-STARTED
