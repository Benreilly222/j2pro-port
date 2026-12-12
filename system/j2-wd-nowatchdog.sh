#!/bin/bash
# Cheip's "no boot on the GPU in 10 minutes -> SwiftShader" watchdog: every
# Start leaves one running, and an old one kills the current boot. This phone
# has no SwiftShader anyway: turn the watchdog off.
H=/usr/libexec/cheip/cheip-helper.orig
grep -n -F 'if [ ! -e /var/lib/cheip/android-soft ]; then' $H
sed -i 's|if \[ ! -e /var/lib/cheip/android-soft \]; then|if false; then|' $H
echo "watchdog off: $(grep -c -F 'if false; then' $H)"
# stop watchdogs already waiting (helper runs as: /bin/sh .../cheip-helper.orig ...)
pkill -f '^/bin/sh /usr/libexec/cheip/cheip-helper.orig' && echo "old watchdogs stopped"
rm -f /var/lib/cheip/android-soft
waydroid session stop >/dev/null 2>&1
systemctl restart waydroid-container
echo OK
