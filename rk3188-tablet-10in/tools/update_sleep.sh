#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
mount -o remount,rw /system && echo "system rw"
cat /data/local/tmp/blsleep.sh > /system/bin/blsleep.sh
chown root:shell /system/bin/blsleep.sh; chmod 755 /system/bin/blsleep.sh; chcon u:object_r:system_file:s0 /system/bin/blsleep.sh
[ -f /system/bin/install-recovery.sh ] && echo "boot hook present"
sync; mount -o remount,ro /system && echo "system ro"
[ -f /data/local/blsleep.conf ] || echo "TIMEOUT=300" > /data/local/blsleep.conf
settings put system screen_off_timeout 2147483647
stop flash_recovery; sleep 1; start flash_recovery; sleep 3
echo "== service: $(getprop init.svc.flash_recovery)"
logcat -d -s blsleep
echo DONE
