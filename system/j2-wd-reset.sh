#!/bin/bash
# Waydroid: turn off Android's Rescue Party (it wiped /data/data) and reset Android data
set -x
waydroid session stop
systemctl stop waydroid-container
sleep 3
C=/var/lib/waydroid/waydroid.cfg
grep -q '^\[properties\]' $C || printf '\n[properties]\n' >> $C
grep -q disable_rescue $C || sed -i '/^\[properties\]/a persist.sys.disable_rescue = true' $C
waydroid upgrade --offline
grep -n -A8 '^\[properties\]' $C
grep disable_rescue /var/lib/waydroid/waydroid.prop
rm -rf /root/.local/share/waydroid/data
systemctl start waydroid-container
echo RESET-DONE
