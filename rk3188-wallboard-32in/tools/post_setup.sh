#!/system/bin/sh
# Step 6 (runs on the wallboard as root): everything the first wallboard needed after flashing, in one go.
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
T=/data/local/tmp
echo "== disabling car-stereo leftovers (reversible with: pm enable <pkg>)"
for d in MTCManager MTCCanbus Launcher2mtc2; do
  for line in $(pm list packages -f | grep "priv-app/$d/"); do p=${line##*=}; echo "  $p: $(pm disable $p)"; done
done
echo "== display settings (fixed landscape; the poster page rotates itself)"
settings put system screen_brightness_mode 0
settings put system screen_off_timeout 2147483647
settings put system accelerometer_rotation 0
settings put system user_rotation 0
settings put global stay_on_while_plugged_in 7
settings put secure screensaver_enabled 0
echo "TIMEOUT=0" > /data/local/blsleep.conf
echo "   screen sleep timeout: off (Fully / Home Assistant / Screen Off button control the screen)"
echo "== screen sleep v5 + Wi-Fi-at-boot hook"
mount -o remount,rw /system && echo "   system rw"
cat $T/blsleep.sh > /system/bin/blsleep.sh
cat $T/install-recovery-wb.sh > /system/bin/install-recovery.sh
for f in /system/bin/blsleep.sh /system/bin/install-recovery.sh; do chown root:shell $f; chmod 755 $f; chcon u:object_r:system_file:s0 $f 2>/dev/null; done
sync; mount -o remount,ro /system && echo "   system ro"
echo 1 > /sys/class/rkwifi/driver 2>/dev/null
echo "== internal storage (27 GB)"
st() { df | grep -q internal_sd; }
st || { vdc volume mount /mnt/internal_sd >/dev/null 2>&1; sleep 3; }
if st; then echo "   STORAGE OK: $(df | grep internal_sd)"; else echo "   STORAGE NOT MOUNTED - run FORMAT_STORAGE.bat after this finishes"; fi
echo "== WebView: $(dumpsys package com.android.webview | grep versionName)"
echo "== Fully: $(pm list packages de.ozerov.fully)"
echo "== Screen Off app: $(pm list packages com.cmkit.screenoff)"
echo DONE
