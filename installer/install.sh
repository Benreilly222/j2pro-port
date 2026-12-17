#!/bin/sh
# Cheip OS for the Samsung Galaxy J2 Pro 2018 (SM-J250F, j2y18lte)
# Run with the phone in lk2nd fastboot mode, from the unzipped folder.
set -e
cd "$(dirname "$0")"
command -v fastboot >/dev/null || { echo "install fastboot (android platform-tools) first"; exit 1; }
echo "This ERASES the phone. EFS, modem and IMEI are not touched."
fastboot devices
fastboot getvar product 2>&1 | grep -i product || true
printf "Type YES to install Cheip OS: "; read ok
[ "$ok" = "YES" ] || { echo "Cancelled."; exit 1; }
fastboot -S 100M flash cache cache.img
fastboot -S 100M flash userdata samsung-j2y18lte.img
fastboot flash boot lk2nd.img
fastboot reboot
echo "Done. The first start takes about a minute."
