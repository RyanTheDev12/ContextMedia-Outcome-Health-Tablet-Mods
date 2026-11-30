#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
echo "== disabling car-stereo leftovers (reversible with: pm enable <pkg>)"
for d in MTCManager MTCCanbus Launcher2mtc2; do
  for line in $(pm list packages -f | grep "priv-app/$d/"); do p=${line##*=}; echo "  $p: $(pm disable $p)"; done
done
settings put system screen_brightness_mode 0
settings put system screen_off_timeout 2147483647
[ -f /data/local/blsleep.conf ] || echo "TIMEOUT=300" > /data/local/blsleep.conf
echo "== WebView: $(dumpsys package com.android.webview | grep -m1 versionName)"
echo "== screen sleep service: $(getprop init.svc.flash_recovery)"
echo "== network interfaces: $(echo $(ls /sys/class/net))"
echo DONE
