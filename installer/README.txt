Cheip OS for the Samsung Galaxy J2 Pro 2018 (SM-J250F, j2y18lte)
Unofficial port by Benreilly222. Base: KaitoKID's Debian 13, mainline kernel
(youheng7185), lk2nd. Source: https://github.com/Benreilly222/j2pro-port

THIS ERASES THE PHONE. Back up first. Never wipe EFS, modem or fsg.

What you need
- TWRP on the phone (installed with Odin)
- A USB data cable, and fastboot on the computer (Android platform-tools)

1. Put lk2nd on the phone (once)
   Copy lk2nd.img to the phone. In TWRP: Install > Install Image >
   lk2nd.img > Boot > swipe.
2. Start lk2nd fastboot
   Reboot, and hold Volume Down while the phone starts until the lk2nd
   fastboot screen shows.
3. Install
   Windows: double-click install.bat (fastboot.exe next to it or in PATH).
   Linux/macOS: ./install.sh
   It writes cache.img, samsung-j2y18lte.img (Debian + Cheip OS, about
   5 minutes) and lk2nd.img, then restarts the phone.

First start: about a minute, then the Cheip OS setup.
Console/SSH login: user / 1234 (SSH is off; change the password with passwd).
Updates: Settings > System update.

Back to Android: flash a stock ROM with Odin.
