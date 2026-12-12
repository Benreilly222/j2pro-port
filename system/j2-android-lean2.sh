#!/bin/bash
# J2 Pro: Cheip's "lean Android" list, run through `waydroid shell` (Cheip's
# own lxc-attach path does not work on this Debian setup). Android must be
# running. Undo one app:  waydroid shell -- pm enable <package>
S() { timeout 40 waydroid shell -- "$@" 2>/dev/null; }
[ "$(S getprop sys.boot_completed | tr -d '\r\n ')" = 1 ] || { echo "Android is not running: start it first"; exit 1; }
n=0
for p in com.android.deskclock org.lineageos.etar com.android.contacts com.android.gallery3d org.lineageos.eleven \
	org.lineageos.aperture org.lineageos.jelly org.lineageos.recorder com.android.printspooler com.android.bips \
	com.android.egg com.android.wallpaper.livepicker com.android.dreams.basic com.android.dreams.phototable \
	com.android.backupconfirm com.android.sharedstoragebackup com.android.emergency org.lineageos.profiles \
	com.android.htmlviewer com.android.bookmarkprovider org.lineageos.waydroidupdater com.android.statementservice \
	org.calyxos.backup.contacts com.android.onetimeinitializer com.android.dynsystem com.android.managedprovisioning \
	com.android.calculator2 com.android.cameraextensions com.android.companiondevicemanager \
	com.android.printservice.recommendation com.android.ondevicepersonalization.services com.android.adservices.api \
	com.android.nearby.halfsheet com.android.hotspot2.osulogin com.android.customization.themes \
	com.android.providers.calendar com.android.mms.service com.android.se com.android.wallpaperbackup \
	org.lineageos.lineageparts com.android.smspush com.android.simappdialog com.android.carrierdefaultapp \
	com.android.vpndialogs com.android.providers.blockednumber com.android.calllogbackup \
	com.android.providers.userdictionary com.stevesoltys.seedvault org.lineageos.updater; do
	S pm disable-user --user 0 $p | grep -q "new state: disabled" && n=$((n+1))
done
echo "apps turned off: $n"
S device_config put activity_manager max_cached_processes 3
S am kill-all
mkdir -p /var/lib/cheip; touch /var/lib/cheip/android-lean1
echo "$(date) android: lean via waydroid shell ($n apps off)" >> /var/log/cheip-android.txt
sleep 5
free -m | head -2
echo LEAN2-DONE
