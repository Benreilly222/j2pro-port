#!/bin/bash
# J2 Pro: free RAM from Linux background services Cheip OS does not use
set -x
# not used by Cheip (checked in its source): disk automount and UPower daemons
systemctl mask --now udisks2.service upower.service

# small journal kept in RAM only
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/j2-lean.conf <<'EOF'
[Journal]
Storage=volatile
RuntimeMaxUse=12M
EOF
systemctl restart systemd-journald

# browser (GTK): no GVFS and no accessibility bus helpers
mkdir -p /etc/systemd/system/cheip.service.d
cat > /etc/systemd/system/cheip.service.d/j2-lean.conf <<'EOF'
[Service]
Environment=GIO_USE_VFS=local
Environment=NO_AT_BRIDGE=1
Environment=GTK_A11Y=none
EOF
systemctl daemon-reload
pkill -x gvfsd-fuse; pkill -x gvfsd; pkill -f at-spi
systemctl restart cheip
sleep 8
free -m
echo RAM-LEAN-DONE
