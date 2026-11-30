#!/system/bin/sh
# $1 = A or B : which 90-degree sensor remap to install. Also sets ro.sf.hwrotation=0.
V=$1
mount -o remount,rw /system && echo "system rw"
cat /data/local/tmp/sensors_$V.so > /system/lib/hw/sensors.rk30board.so && chmod 644 /system/lib/hw/sensors.rk30board.so && echo "sensor HAL variant $V installed"
: > /data/local/tmp/bp.new
while IFS= read -r l; do case "$l" in ro.sf.hwrotation=*) echo "ro.sf.hwrotation=0" ;; *) echo "$l" ;; esac; done < /system/build.prop >> /data/local/tmp/bp.new
cat /data/local/tmp/bp.new > /system/build.prop; chmod 644 /system/build.prop
grep hwrotation /system/build.prop
sync; mount -o remount,ro /system && echo "system ro"
settings put system accelerometer_rotation 1
echo "rebooting"; reboot
