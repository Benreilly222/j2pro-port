#!/bin/sh
# Cheip OS boot logo on the J2 Pro instead of the white kernel text.
# Run as root from the folder that holds the Cheip Plymouth theme files.
# Undo: cp /mnt/cache/extlinux/extlinux.conf.verbose /mnt/cache/extlinux/extlinux.conf
set -e
cd "$(dirname "$0")"

# 1. Plymouth with the Cheip theme (the same logo the Lumia shows)
export DEBIAN_FRONTEND=noninteractive
apt-get install -y --no-install-recommends plymouth
mkdir -p /usr/share/plymouth/themes/cheip
cp cheip.plymouth cheip.script core.png halo.png word.png /usr/share/plymouth/themes/cheip/
mkdir -p /etc/plymouth
printf '[Daemon]\nTheme=cheip\nShowDelay=0\nDeviceTimeout=8\n' > /etc/plymouth/plymouthd.conf

# 2. Cheip takes the screen from Plymouth: the logo stays until the shell draws
mkdir -p /etc/systemd/system/cheip.service.d
printf '[Unit]\nAfter=plymouth-start.service\n[Service]\nExecStartPre=-/usr/bin/plymouth quit --retain-splash\n' \
	> /etc/systemd/system/cheip.service.d/j2-splash.conf
systemctl daemon-reload

# 3. Kernel line: no text on the screen (console only on the serial port),
#    no cursor, the splash. The old file is kept, the second menu entry
#    stays verbose for debugging
mkdir -p /mnt/cache
mountpoint -q /mnt/cache || mount PARTLABEL=cache /mnt/cache
E=/mnt/cache/extlinux/extlinux.conf
[ -f $E.verbose ] || cp $E $E.verbose
python3 - "$E" <<'EOF'
import sys
p = sys.argv[1]
out, label = [], None
for line in open(p):
    s = line.strip()
    if s.startswith("label "):
        label = s.split()[1]
    if s.startswith("append ") and label == "debian":
        args = [a for a in s.split()[1:] if a not in ("console=tty0", "ignore_loglevel", "quiet", "splash")
                and not a.startswith(("loglevel=", "vt.global_cursor_default=", "plymouth."))]
        args += ["quiet", "loglevel=3", "splash", "plymouth.ignore-serial-consoles", "vt.global_cursor_default=0"]
        line = "  append " + " ".join(args) + "\n"
    out.append(line)
open(p, "w").write("".join(out))
EOF
sync
echo "== new extlinux.conf =="; cat $E
echo "splash ready: restart the phone"
