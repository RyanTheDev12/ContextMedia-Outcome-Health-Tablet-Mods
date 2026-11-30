#!/system/bin/sh
mount -o remount,rw /system && echo "system rw"
cat /data/local/tmp/libhwui.so > /system/lib/libhwui.so && chmod 644 /system/lib/libhwui.so && echo "updated libhwui.so"
sync; mount -o remount,ro /system && echo "system ro"
echo "rebooting"; reboot
