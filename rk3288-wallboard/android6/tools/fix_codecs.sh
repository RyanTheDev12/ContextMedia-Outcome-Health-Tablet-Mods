#!/system/bin/sh
mount -o remount,rw /system && echo "system rw"
[ -f /system/etc/media_codecs_rk.xml.bak ] || cp /system/etc/media_codecs.xml /system/etc/media_codecs_rk.xml.bak
cat /data/local/tmp/media_codecs.xml > /system/etc/media_codecs.xml && chmod 644 /system/etc/media_codecs.xml && echo "software video decoders enabled"
sync; mount -o remount,ro /system && echo "system ro"
echo "rebooting"; reboot
