#!/usr/bin/python3 -I
# Rewrites the ROM zip so TWRP's old busybox unzip (1.22, no zip64) can read
# it: every entry gets real sizes in its header (rootfs.tar.xz is 1.3 GB,
# under the 4 GB limit). The data is copied as it is, nothing recompressed.
import os, sys, time, zipfile

src = sys.argv[1]
tmp = src + ".new"
now = time.localtime()[:6]
with zipfile.ZipFile(src) as zin, zipfile.ZipFile(tmp, "w", zipfile.ZIP_STORED, allowZip64=False) as zout:
    for info in zin.infolist():
        out = zipfile.ZipInfo(info.filename, date_time=now)
        out.compress_type = zipfile.ZIP_STORED
        out.external_attr = 0o644 << 16
        out.file_size = info.file_size
        with zin.open(info) as r, zout.open(out, "w", force_zip64=False) as w:
            while True:
                b = r.read(1 << 20)
                if not b:
                    break
                w.write(b)
        print(f"{info.filename} {info.file_size >> 20} MB", flush=True)
os.replace(tmp, src)
# check: no zip64 left, every size real
with zipfile.ZipFile(src) as z:
    for i in z.infolist():
        assert i.file_size < 0xFFFFFFFF and not i.extra, i.filename
    print("zip64 free:", len(z.infolist()), "entries")
