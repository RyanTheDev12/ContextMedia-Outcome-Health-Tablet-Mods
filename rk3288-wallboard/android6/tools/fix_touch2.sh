#!/system/bin/sh
mount -o remount,rw /system && echo "system rw"
cat /data/local/tmp/libandroid_servers.so > /system/lib/libandroid_servers.so && chmod 644 /system/lib/libandroid_servers.so && echo "input service patched (touch follows screen rotation)"
sync; mount -o remount,ro /system && echo "system ro"
echo "rebooting"; reboot
