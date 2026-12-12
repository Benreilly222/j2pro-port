# Cheip OS for Samsung Galaxy J2 Pro 2018 (SM-J250F, j2y18lte)

An unofficial port of [Cheip OS](https://github.com/cheipstudio-cmyk/cheip-os), a Rust + Slint phone shell, to the Galaxy J2 Pro 2018 (Snapdragon 425 / MSM8917). It runs on a mainline Linux kernel and KaitoKID's Debian 13 arm64, and starts from lk2nd.

## What works

- Touch, display and GPU (Adreno 308, freedreno)
- WiFi
- Built-in browser with search engine choice
- Android apps through Waydroid (LineageOS 20, 64-bit), with internet
- Battery percentage and charging state
- Restart
- Camera preview with libcamera 0.8 (quality is still low)

## What does not work yet

- Power off (the phone hangs at a black screen; use restart)
- Flashlight
- Calls and SMS (the modem registers, but calls do not connect)
- Rear camera image is mirrored
- Camera colours have a green tint

## What this repo holds

| Folder | What it is |
|---|---|
| `.github/workflows/waydroid-kernel.yml` | Builds the kernel: youheng7185/linux_j2y18lte at a fixed commit, `kaito.config` plus binder, network, ACL and dma-heap options for Waydroid |
| `.github/workflows/cheip-shell.yml` | Builds cheip-shell from upstream Cheip OS with the J2 Pro patches (home key, battery status, search engine, camera mirror) |
| `.github/workflows/libcamera.yml` | Builds libcamera 0.8.0 with the GPU software ISP |
| `system/` | Scripts and services installed on the phone (Waydroid setup, RAM tuning, camera loading, safe restart helper) |
| `tools/` | Debug scripts used during the port |
| `dtb/` | KaitoKID's device tree with the touchkey node added |
| `kaito.config` | KaitoKID's kernel config, the base for the kernel build |

## System updates (OTA)

Phones running this ROM get updates in **Settings → System update**. How it works:

1. Run the **Build Cheip shell** workflow with a release number in `j2rev` (1, 2, 3...) and a short note.
2. The workflow builds cheip-shell, packs it with the helper scripts, signs the package with the `OTA_KEY` secret and puts it in a GitHub release.
3. It then writes `ota/stable/manifest.json`. Phones read that file, see the new version (for example `0.6.34-j2.2`), download the package, check the signature against `/etc/cheip/j2-ota.pub` and install it.

A package that is not signed with the matching key is refused.

## Credits

- **KaitoKID**: Debian 13 build, kernel config and device tree for the J2 Pro. Used with permission.
- **youheng7185**: mainline kernel for j2y18lte ([linux_j2y18lte](https://github.com/youheng7185/linux_j2y18lte))
- **lk2nd** team (msm8916-mainline): bootloader
- **Cheip Studio**: Cheip OS
- **postmarketOS / msm8916-mainline** community: the drivers this all stands on
- **Waydroid** and **LineageOS**: Android container and image
- **libcamera** project

Port by Falil ([Benreilly222](https://github.com/Benreilly222)).

## Licence

Cheip OS is GPL-3.0-or-later and the Linux kernel is GPL-2.0. The changes in this repo follow those licences: scripts and patches here are GPL-3.0-or-later, kernel changes are GPL-2.0.

## Warning

This is an unofficial port. Flashing it erases your Android ROM. Back up your EFS partition first and never wipe the EFS, modem or fsg partitions. Use it at your own risk.
