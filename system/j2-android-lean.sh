#!/bin/bash
# J2 Pro: lighter Android (Cheip OS Lumia optimizations) + better compressed RAM
set -x

# 1. Cheip's "lean Android" (made on the Lumia 735): ~50 unused Android apps
#    and services off, at most 3 apps kept cached. Runs once, next time Android
#    has booted. Undo one app:  waydroid shell -- pm enable <package>
mkdir -p /var/lib/cheip
touch /var/lib/cheip/android-lean-test
rm -f /var/lib/cheip/android-lean1

# 2. Bigger compressed RAM: zstd packs about 3:1, so 100% of RAM as zram
#    holds much more than the 60% lz4 one
cat > /etc/default/zramswap <<'EOF'
ALGO=zstd
PERCENT=100
PRIORITY=100
EOF
systemctl restart zramswap || true

# 3. Kernel memory settings that suit zram (as on Android phones)
cat > /etc/sysctl.d/90-j2-zram.conf <<'EOF'
vm.swappiness=150
vm.page-cluster=0
vm.vfs_cache_pressure=150
vm.watermark_scale_factor=125
EOF
sysctl --system >/dev/null

swapon --show
free -m
echo LEAN-DONE
