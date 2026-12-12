#!/bin/sh
# One-time deep cleanup for Cheip OS on the J2 Pro. Runs once at boot, then turns itself off.
LOG=/root/j2-optimize.log
rm -f /root/.j2-optimize-pending
export DEBIAN_FRONTEND=noninteractive

# Never remove anything matching these (Cheip OS, Wi-Fi, sound, GPU, Bluetooth, desktop, base system)
PROTECT='^(network-manager|wpasupplicant|bluez|pulseaudio|pipewire|wireplumber|alsa|gstreamer1\.0-(plugins-base|plugins-good|alsa|pulseaudio)|libgstreamer|mesa|libgl1|libegl|libgles|libgbm|libdrm|libllvm|libinput|libseat|libudev|libxkbcommon|libfontconfig|systemd|udev|dbus|sudo|apt|dpkg|e2fsprogs|lightdm|lxqt|pcmanfm|openbox|xserver|xorg|xinit|modemmanager|libqmi|libmbim|firmware|linux-firmware|openssh|ca-certificates|iw|wireless|rfkill|locales|libc6|kmod|util-linux|coreutils|bash|login|passwd|init|policykit|polkit)'

{
echo "=== J2 optimize $(date) ==="
df -h /

# 1. Keep Cheip's libraries even if autoremove would like them gone
apt-mark manual libfontconfig1 libxkbcommon0 libxkbcommon-x11-0 libinput10 libudev1 libseat1 \
  libgbm1 libegl1 libgles2 gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-alsa 2>/dev/null

# 2. Remove packages, but only when nothing protected goes with them
try_purge() {
  for p in "$@"; do
    dpkg -s "$p" >/dev/null 2>&1 || continue
    gone=$(apt-get -s purge "$p" 2>/dev/null | awk '/^Purg /{print $2}')
    bad=$(echo "$gone" | grep -E "$PROTECT")
    if [ -n "$bad" ]; then
      echo "--- SKIP $p (would also remove: $(echo $bad))"
    else
      echo "--- removing $p (+ $(echo "$gone" | wc -l) packages)"
      apt-get purge -y "$p"
    fi
  done
}
try_purge $(dpkg-query -W -f '${Package}\n' 'linux-image-*' 2>/dev/null)
try_purge libwebkit2gtk-4.1-0 libjavascriptcoregtk-4.1-0 qmmp evolution-data-server \
  libgdal36 proj-data libspatialite8t64 libgdcm3.0t64 libdnnl3.6 libonnxruntime1.21 \
  libflite1 cpp-14-aarch64-linux-gnu cpp-14 gcc-14 qt6-translations-l10n \
  libmagickcore-7.q16-10 libgs10 fonts-urw-base35 poppler-data samba-libs \
  xfce4-panel
# autoremove: first keep anything protected it wants to take
keep=$(apt-get -s autoremove 2>/dev/null | awk '/^Remv /{print $2}' | grep -E "$PROTECT")
[ -n "$keep" ] && { echo "--- keeping: $(echo $keep)"; apt-mark manual $keep; }
apt-get autoremove --purge -y
apt-get clean

# 3. English only, no docs/man pages (also for future installs)
cat > /etc/dpkg/dpkg.cfg.d/01-j2-nodoc <<'CFG'
path-exclude=/usr/share/doc/*
path-include=/usr/share/doc/*/copyright
path-exclude=/usr/share/man/*
path-exclude=/usr/share/info/*
path-exclude=/usr/share/locale/*
path-include=/usr/share/locale/en*
path-include=/usr/share/locale/locale.alias
CFG
find /usr/share/doc -mindepth 1 ! -name copyright ! -type d -delete 2>/dev/null
find /usr/share/doc -mindepth 1 -type d -empty -delete 2>/dev/null
rm -rf /usr/share/man/* /usr/share/info/*
for d in /usr/share/locale/*; do
  case "${d##*/}" in en*|locale.alias) ;; *) rm -rf "$d" ;; esac
done

# 4. Caches and old browser data (apps already removed). Cheip settings are kept.
rm -rf /root/.cache /root/.mozilla /root/.config/google-chrome /root/.config/chromium
for h in /home/*; do
  rm -rf "$h/.cache" "$h/.mozilla" "$h/.config/google-chrome" "$h/.config/chromium"
done
rm -rf /var/cache/apt/*.bin /var/tmp/*

# 5. Logs
journalctl --vacuum-size=20M
find /var/log -type f \( -name '*.gz' -o -name '*.[0-9]' -o -name '*.old' \) -delete

echo "=== biggest left in /home and /root ==="
du -sh /home/* /root/* /root/.[!.]* 2>/dev/null | sort -h | tail -15
echo "=== done ==="
df -h /
} >> "$LOG" 2>&1
systemctl disable j2-optimize.service >> "$LOG" 2>&1
exit 0
