#!/bin/bash
# 1) Restart hang: Cheip freezes Android (Suspended); a frozen container blocks
#    shutdown. This service unfreezes and stops Android first.
# 2) Back/Recent keys: dtb with the touchkey (ABOV A96T316AU) node.
set -x
cat > /etc/systemd/system/j2-waydroid-shutdown.service <<'EOF'
[Unit]
Description=Unfreeze and stop Android before shutdown (J2 Pro)
After=waydroid-container.service
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/true
ExecStop=-/usr/bin/lxc-unfreeze -P /var/lib/waydroid/lxc -n waydroid
ExecStop=-/usr/bin/timeout 15 /usr/bin/waydroid session stop
ExecStop=-/usr/bin/timeout 20 /usr/bin/lxc-stop -P /var/lib/waydroid/lxc -n waydroid -k
TimeoutStopSec=45
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now j2-waydroid-shutdown.service
# shorter wait for services that hang at shutdown
mkdir -p /etc/systemd/system.conf.d
printf '[Manager]\nDefaultTimeoutStopSec=15s\n' > /etc/systemd/system.conf.d/j2-stop.conf

# dtb with touchkeys (old one kept as .kaito)
mkdir -p /mnt/cache
mountpoint -q /mnt/cache || mount PARTLABEL=cache /mnt/cache
mountpoint -q /mnt/cache || { echo "CACHE MOUNT FAIL"; exit 1; }
D=/mnt/cache/msm8917-samsung-j2y18lte.dtb
test -s /tmp/msm8917-samsung-j2y18lte.dtb || { echo "NO NEW DTB"; exit 1; }
cp -n $D $D.kaito
cp /tmp/msm8917-samsung-j2y18lte.dtb $D
sync
ls -la /mnt/cache/*.dtb*
modinfo -n a96t316au
echo FIX-DONE
