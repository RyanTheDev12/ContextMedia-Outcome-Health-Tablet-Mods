#!/system/bin/sh
grep -q "cmkit@wallboard" /proc/version || { echo "STOP: not the cmkit Android 7 wallboard"; exit 1; }
GOT=$(md5sum /data/local/tmp/framework-res.orig.apk | cut -d' ' -f1)
[ "$GOT" = "f0bdb5aebfb65a0a2c4753f9ca51bce9" ] || { echo "STOP: copy damaged ($GOT)"; exit 1; }
mount -o rw,remount /system || { echo "STOP: cannot remount /system"; exit 1; }
cp /data/local/tmp/framework-res.orig.apk /system/framework/framework-res.apk && chmod 644 /system/framework/framework-res.apk && chown root:root /system/framework/framework-res.apk
sync
NOW=$(md5sum /system/framework/framework-res.apk | cut -d' ' -f1)
[ "$NOW" = "f0bdb5aebfb65a0a2c4753f9ca51bce9" ] || { echo "ERROR: write failed ($NOW)"; exit 1; }
rm /data/local/tmp/framework-res.orig.apk
echo "framework-res restored - rebooting"
reboot
