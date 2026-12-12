#!/bin/sh
# One-time cleanup for Cheip OS on the J2 Pro. Runs once at boot, then turns itself off.
LOG=/root/j2-cleanup.log
rm -f /root/.j2-cleanup-pending
{
  echo "=== J2 cleanup $(date) ==="
  df -h /
  export DEBIAN_FRONTEND=noninteractive
  for p in google-chrome-stable firefox-esr papirus-icon-theme pocketsphinx-en-us \
           linux-image-6.12.115+deb13.1-arm64 linux-image-arm64 \
           libreoffice-core libreoffice-writer libreoffice-calc libreoffice-common; do
    if dpkg -s "$p" >/dev/null 2>&1; then
      echo "--- removing $p"
      apt-get purge -y "$p"
    fi
  done
  apt-get autoremove --purge -y
  apt-get clean
  journalctl --vacuum-size=50M
  echo "=== done ==="
  df -h /
} >> "$LOG" 2>&1
systemctl disable j2-cleanup.service >> "$LOG" 2>&1
exit 0
