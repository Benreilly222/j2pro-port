#!/sbin/sh
# TWRP: finish a ROM install that stopped halfway (sideload ended early).
# Needs the ROM zip at /tmp/r/rom.zip with userdata mounted on /tmp/r.
set -e
R=/tmp/r
Z=$R/rom.zip
[ -f $Z ] || { echo "no $Z"; exit 1; }
# TWRP's busybox 1.22 tar runs out of memory on this archive: a newer
# static busybox (Debian 1.37) does the unpacking
BB=""
for b in /tmp/bb-arm64 /tmp/bb-armhf; do
	chmod 755 $b 2>/dev/null && $b true 2>/dev/null && { BB=$b; break; }
done
[ -n "$BB" ] || { echo "no working busybox in /tmp"; exit 1; }
echo "using $BB"
echo "1/4 unpacking the whole rootfs (15-20 min)..."
$BB unzip -p $Z rootfs.tar.xz | $BB xz -dc | $BB tar -xpf - -C $R
[ -f $R/var/lib/j2-firstboot-pending ] && [ -f $R/etc/passwd ] || { echo "rootfs NOT complete"; exit 1; }
echo "   rootfs complete"

echo "2/4 kernel files to cache..."
rm -rf /tmp/b; mkdir -p /tmp/b
unzip -o -q $Z 'boot/*' -d /tmp/b
mkdir -p /cache/extlinux
cp /tmp/b/boot/Image /tmp/b/boot/msm8917-samsung-j2y18lte.dtb /tmp/b/boot/j2-emmc-initramfs.cpio.gz /cache/
cp /tmp/b/boot/extlinux.conf /tmp/b/boot/extlinux.conf.verbose /cache/extlinux/
ls -l /cache /cache/extlinux

echo "3/4 SSH on (for the developer phone)..."
ln -sf /usr/lib/systemd/system/ssh.service $R/etc/systemd/system/multi-user.target.wants/ssh.service

echo "4/4 cleaning up..."
rm -f $Z
rm -rf /tmp/b
sync
echo "ALL DONE: reboot to system"
