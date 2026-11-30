#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
echo "== removing modified Fully build: $(pm uninstall de.ozerov.fully)"
echo "== sleep service diagnostics"
getprop init.svc.flash_recovery
ls -lZ /system/bin/install-recovery.sh /system/bin/blsleep.sh /system/bin/busybox
logcat -d -s blsleep
dmesg | grep -iE 'flash_recovery|install-recovery' 
echo "-- input devices:"; grep -E '^(N|H):' /proc/bus/input/devices
echo "-- manual run (5s):"; ( /system/bin/sh /system/bin/blsleep.sh & ) ; sleep 5; ps | grep -E 'getevent|blsleep|sh$'; ls -l /dev/blsleep.activity
