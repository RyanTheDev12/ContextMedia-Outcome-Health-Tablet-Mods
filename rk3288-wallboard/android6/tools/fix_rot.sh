#!/system/bin/sh
mount -o remount,rw /system && echo "system rw"
cat /data/local/tmp/framework-res.apk > /system/framework/framework-res.apk && chmod 644 /system/framework/framework-res.apk && echo "updated framework-res.apk"
sync; mount -o remount,ro /system && echo "system ro"
settings put system accelerometer_rotation 1
echo "rebooting"; reboot
