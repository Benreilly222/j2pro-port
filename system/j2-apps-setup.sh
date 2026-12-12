#!/bin/sh
# One-time setup: Cheip Web browser, video codecs and a terminal app (Console).
# Runs once at boot, waits for Wi-Fi, then turns itself off.
LOG=/root/j2-apps-setup.log
export DEBIAN_FRONTEND=noninteractive
{
echo "=== J2 apps setup $(date) ==="
# finish anything a sudden restart left half-installed
dpkg --configure -a
apt-get -f install -y
# wait up to 15 minutes for the internet (Wi-Fi connects after Cheip starts)
i=0
until apt-get update >/dev/null 2>&1; do
  i=$((i+1)); [ $i -ge 90 ] && { echo "no internet, will try again next boot"; exit 0; }
  sleep 10
done
echo "--- internet ok"
apt-get install -y --no-install-recommends python3-gi gir1.2-gtk-4.0 gir1.2-webkit-6.0 \
  gstreamer1.0-libav gnome-console && ok=1
if [ -x /usr/local/share/cheip/cheip-web ]; then
  install -m 755 /usr/local/share/cheip/cheip-web /usr/bin/cheip-web
fi
ls -l /usr/bin/cheip-web
apt-get clean
if [ "${ok:-0}" = 1 ]; then
  rm -f /root/.j2-apps-pending
  echo "=== done ==="
else
  echo "=== install failed, will try again next boot ==="
fi
df -h /
} >> "$LOG" 2>&1
[ -e /root/.j2-apps-pending ] || systemctl disable j2-apps-setup.service >> "$LOG" 2>&1
exit 0
