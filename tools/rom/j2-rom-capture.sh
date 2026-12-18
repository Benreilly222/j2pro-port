#!/bin/sh
# Makes the public Cheip OS ROM for the Galaxy J2 Pro from this phone, as a
# TWRP-flashable zip, WITHOUT the owner's personal data. Nothing on this
# phone is deleted or changed: the clean copy is made in the tar stream.
# Run detached:  systemd-run --unit=j2-rom sh /tmp/rom/j2-rom-capture.sh
# Watch:         tail -f /var/tmp/j2-rom.log
set -e
HERE=$(dirname "$(readlink -f "$0")")
OUT=/var/tmp/j2-rom
LOG=/var/tmp/j2-rom.log
VER=$(grep -a -o -m1 -E '0\.[0-9]+\.[0-9]+-j2\.[0-9]+' /usr/local/bin/cheip-shell | head -n1)
NAME="CheipOS-J2Pro-${VER:-test}-$(date +%Y%m%d)"
exec >> "$LOG" 2>&1
echo "== $(date) start $NAME"
command -v xz >/dev/null || DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends xz-utils
command -v xz >/dev/null || { echo "xz missing: stop"; exit 1; }
# whatever happens: the bind mount goes and Cheip comes back
cleanup() { umount /mnt/j2-romsrc 2>/dev/null; systemctl start waydroid-container cheip 2>/dev/null; }
trap cleanup EXIT

rm -rf "$OUT"; mkdir -p "$OUT/stage/etc" "$OUT/boot"

# ---- 1. Boot files: lk2nd (boot partition) and the cache partition files
dd if=/dev/disk/by-partlabel/boot of="$OUT/boot/lk2nd.img" bs=1M status=none
mkdir -p /mnt/cache; mountpoint -q /mnt/cache || mount PARTLABEL=cache /mnt/cache
cp /mnt/cache/Image /mnt/cache/msm8917-samsung-j2y18lte.dtb /mnt/cache/j2-emmc-initramfs.cpio.gz "$OUT/boot/"
cp /mnt/cache/extlinux/extlinux.conf "$OUT/boot/extlinux.conf"
cp /mnt/cache/extlinux/extlinux.conf.verbose "$OUT/boot/extlinux.conf.verbose" 2>/dev/null || true

# ---- 2. Clean replacements for files that hold the owner's accounts
S="$OUT/stage"
# accounts: the owner's "kaito" removed; "user" (password 1234, sudo) for
# everyone; root locked
grep -v '^kaito:' /etc/passwd > "$S/etc/passwd"
HASH=$(openssl passwd -6 1234)
awk -F: -v h="$HASH" 'BEGIN{OFS=":"} $1=="kaito"{next} $1=="user"{$2=h} $1=="root"{$2="!"} {print}' /etc/shadow > "$S/etc/shadow"
for g in group gshadow; do
	awk -F: 'BEGIN{OFS=":"} $1=="kaito"{next} {
		n=split($NF, m, ","); o=""; for(i=1;i<=n;i++) if (m[i]!="kaito" && m[i]!="") o = o (o==""?"":",") m[i]; $NF=o; print }' /etc/$g > "$S/etc/$g"
done
# "user" in sudo
grep -q '^user:' "$S/etc/passwd" || { echo "no account named user: stop"; exit 1; }
awk -F: 'BEGIN{OFS=":"} $1=="sudo"{ if ($4 !~ /(^|,)user(,|$)/) $4 = ($4=="" ? "user" : $4 ",user") } {print}' "$S/etc/group" > "$S/etc/group.n" && mv "$S/etc/group.n" "$S/etc/group"
chmod 644 "$S/etc/passwd" "$S/etc/group"; chmod 640 "$S/etc/shadow" "$S/etc/gshadow"
chown root:shadow "$S/etc/shadow" "$S/etc/gshadow" 2>/dev/null || true
: > "$S/etc/machine-id"; chmod 444 "$S/etc/machine-id"
# first start on a new phone: its own SSH host keys
mkdir -p "$S/etc/systemd/system/multi-user.target.wants" "$S/usr/local/sbin"
cat > "$S/usr/local/sbin/j2-firstboot" <<'EOF'
#!/bin/sh
# once, on a freshly flashed phone
ssh-keygen -A
rm -f /var/lib/j2-firstboot-pending
EOF
chmod 755 "$S/usr/local/sbin/j2-firstboot"
mkdir -p "$S/var/lib"; : > "$S/var/lib/j2-firstboot-pending"
printf '[Unit]\nDescription=J2 Pro first start\nConditionPathExists=/var/lib/j2-firstboot-pending\n[Service]\nType=oneshot\nExecStart=/usr/local/sbin/j2-firstboot\n[Install]\nWantedBy=multi-user.target\n' > "$S/etc/systemd/system/j2-firstboot.service"
ln -sf /etc/systemd/system/j2-firstboot.service "$S/etc/systemd/system/multi-user.target.wants/j2-firstboot.service"

# ---- 3. What stays out of the ROM
cat > "$OUT/exclude" <<'EOF'
./etc/passwd
./etc/shadow
./etc/group
./etc/gshadow
./etc/passwd-
./etc/shadow-
./etc/group-
./etc/gshadow-
./etc/machine-id
./etc/ssh/ssh_host_*
./etc/NetworkManager/system-connections/*
./etc/systemd/system/multi-user.target.wants/ssh.service
./etc/systemd/system/sockets.target.wants/ssh.socket
./home/kaito
./root/*
./root/.[!.]*
./home/user/*
./home/user/.[!.]*
./etc/skel/.config
./etc/skel/.local
./var/lib/NetworkManager/*
./var/lib/bluetooth/*
./var/lib/systemd/random-seed
./var/lib/dhcp/*
./var/log/*
./var/cache/apt/archives/*.deb
./var/lib/apt/lists/*
./var/tmp/*
./tmp/*
./usr/local/bin/cheip-shell.prev
./usr/local/bin/cheip-shell.bak
./swapfile
./lost+found/*
EOF

# root's folder: only the skeleton
mkdir -p "$S/root"; chmod 700 "$S/root"
cp /etc/skel/.bashrc /etc/skel/.profile "$S/root/" 2>/dev/null || true

# ---- 4. The root filesystem as it is on disk (bind mount: no /proc, /mnt...)
B=/mnt/j2-romsrc; mkdir -p $B
mountpoint -q $B || mount --bind / $B
# a quiet system while it is read: Android and the shell stopped
systemctl stop cheip 2>/dev/null || true
timeout 20 waydroid session stop 2>/dev/null || true
systemctl stop waydroid-container 2>/dev/null || true
sync

echo "== sizes (top) of what goes in"
du -xsh $B/usr $B/var/lib/waydroid $B/home/user $B/opt 2>/dev/null || true

cat > "$OUT/mkzip.py" <<'EOF'
import os, subprocess, sys, zipfile
out, src, stage, excl, boot, binary = sys.argv[1:7]
tar = subprocess.Popen(["tar", "-cpf", "-", "--numeric-owner", "--xattrs", "--xattrs-include=*", "--acls",
                        "--one-file-system", "-X", excl, "-C", src, ".",
                        "--transform", "s,^stage,.,", "-C", os.path.dirname(stage), "stage"],
                       stdout=subprocess.PIPE)
xz = subprocess.Popen(["xz", "-T3", "-6", "-c"], stdin=tar.stdout, stdout=subprocess.PIPE)
tar.stdout.close()
with zipfile.ZipFile(out, "w", zipfile.ZIP_STORED, allowZip64=True) as z:
    z.write(binary, "META-INF/com/google/android/update-binary")
    z.writestr("META-INF/com/google/android/updater-script", "# shell installer: see update-binary\n")
    for f in sorted(os.listdir(boot)):
        z.write(os.path.join(boot, f), "boot/" + f)
    n = 0
    with z.open("rootfs.tar.xz", "w", force_zip64=True) as dst:
        while True:
            b = xz.stdout.read(1 << 20)
            if not b:
                break
            dst.write(b)
            n += len(b)
            if n % (100 << 20) < (1 << 20):
                print(f"rootfs.tar.xz {n >> 20} MB", flush=True)
if tar.wait() not in (0, 1) or xz.wait() != 0:   # tar 1 = a file changed while read
    sys.exit("tar/xz failed")
print("zip ok", flush=True)
EOF
python3 "$OUT/mkzip.py" "$OUT/$NAME.zip" $B "$S" "$OUT/exclude" "$OUT/boot" "$HERE/update-binary"
# TWRP's busybox unzip cannot read zip64: real sizes in every header
python3 "$HERE/j2-rezip.py" "$OUT/$NAME.zip"

umount $B
systemctl start waydroid-container 2>/dev/null || true
systemctl start cheip 2>/dev/null || true

# ---- 5. Check: nothing personal in the list of files
echo "== check"
python3 - "$OUT/$NAME.zip" <<'EOF'
import sys, zipfile, subprocess
z = zipfile.ZipFile(sys.argv[1])
for i in z.infolist():
    print(f"  {i.filename} {i.file_size >> 20} MB")
p = subprocess.Popen("xz -dc | tar -tvf -", shell=True, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=False)
import threading
def feed():
    with z.open("rootfs.tar.xz") as f:
        while True:
            b = f.read(1 << 20)
            if not b: break
            p.stdin.write(b)
    p.stdin.close()
threading.Thread(target=feed).start()
lst = p.stdout.read().decode(errors="replace").splitlines()
p.wait()
print("  files in rootfs:", len(lst))
bad = [l for l in lst if any(k in l for k in ("home/kaito", "system-connections/", "ssh_host_", ".bash_history",
                                               "./root/.local", "./root/.config", "./root/Pictures", "cheip-shell.prev"))]
print("  personal leftovers:", len(bad))
for l in bad[:20]:
    print("   ", l)
for l in lst:
    if l.split()[-1] in ("./etc/shadow", "./etc/passwd", "./etc/machine-id"):
        print("   ", l)
EOF
sha256sum "$OUT/$NAME.zip" | tee "$OUT/$NAME.zip.sha256"
chmod 644 "$OUT/$NAME.zip" "$OUT/$NAME.zip.sha256"
ls -l "$OUT"
echo "== $(date) DONE $OUT/$NAME.zip"
