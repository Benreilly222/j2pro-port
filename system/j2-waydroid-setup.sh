#!/bin/bash
# J2 Pro: Waydroid (Android apps) for Cheip OS on Debian 13
# run as root:  systemd-run --unit=j2-waydroid /bin/bash /root/j2-waydroid-setup.sh
exec > /root/j2-waydroid-setup.log 2>&1
set -x
export DEBIAN_FRONTEND=noninteractive

dpkg --configure -a
apt-get update
apt-get install -y --no-install-recommends curl ca-certificates wget unzip lxc zram-tools python3 || exit 1

# Waydroid's own Debian repository (Debian 13 has no waydroid package)
curl -fsSL https://repo.waydro.id/waydroid.gpg -o /usr/share/keyrings/waydroid.gpg || exit 1
echo "deb [signed-by=/usr/share/keyrings/waydroid.gpg] https://repo.waydro.id/ trixie main" > /etc/apt/sources.list.d/waydroid.list
apt-get update
for t in 1 2 3; do apt-get install -y waydroid && break; sleep 5; done
test -x /usr/bin/waydroid || { echo "=== waydroid install FAILED ==="; exit 1; }

# Android only when Cheip asks for it (saves RAM at boot)
systemctl disable --now waydroid-container || true

# Cheip's helper was written for Alpine/OpenRC: rc-service -> systemctl
cat > /usr/local/bin/rc-service <<'EOF'
#!/bin/sh
# rc-service NAME ACTION  ->  systemctl ACTION NAME
case "$1" in -*) shift ;; esac
svc=$1; act=${2:-status}
exec systemctl "$act" "$svc"
EOF
chmod 755 /usr/local/bin/rc-service
cat > /usr/local/bin/rc-update <<'EOF'
#!/bin/sh
exit 0
EOF
chmod 755 /usr/local/bin/rc-update

# 64-bit Android images instead of the Lumia's 32-bit ones
H=/usr/libexec/cheip/cheip-helper.orig
[ -f $H ] || H=/usr/libexec/cheip/cheip-helper
cp -n $H $H.before-waydroid
sed -i 's|/waydroid_arm/|/waydroid_arm64/|g' $H
grep -n "waydroid_arm" $H

# compressed RAM swap (1.3 GB phone)
cat > /etc/default/zramswap <<'EOF'
ALGO=lz4
PERCENT=60
PRIORITY=100
EOF
systemctl enable zramswap
systemctl restart zramswap || true
swapon --show

apt-get clean
df -h /
echo "=== done ==="
