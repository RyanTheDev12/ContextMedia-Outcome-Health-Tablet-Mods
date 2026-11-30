#!/system/bin/sh
grep -q "cmkit@wallboard" /proc/version || { echo "STOP: not the cmkit Android 7 wallboard"; exit 1; }
[ "$(md5sum /data/local/tmp/bluetooth.default.ugoos.so | cut -d' ' -f1)" = "45c0585a1cd7a4b2f7b200bb9dda12de" ] || { echo "STOP: stack copy damaged"; exit 1; }
[ "$(md5sum /data/local/tmp/libbt-vendor.ugoos.so | cut -d' ' -f1)" = "5e5aaa761d47578262f46a3cd7452b6d" ] || { echo "STOP: vendor lib copy damaged"; exit 1; }
mount -o rw,remount /system || { echo "STOP: cannot remount /system"; exit 1; }
svc bluetooth disable 2>/dev/null
[ -f /system/lib/hw/bluetooth.default.so.tinker ] || cp /system/lib/hw/bluetooth.default.so /system/lib/hw/bluetooth.default.so.tinker
cp /data/local/tmp/bluetooth.default.ugoos.so /system/lib/hw/bluetooth.default.so
cp /data/local/tmp/libbt-vendor.ugoos.so /system/lib/libbt-vendor.so
chmod 644 /system/lib/hw/bluetooth.default.so /system/lib/libbt-vendor.so
chown root:root /system/lib/hw/bluetooth.default.so /system/lib/libbt-vendor.so
sync
[ "$(md5sum /system/lib/hw/bluetooth.default.so | cut -d' ' -f1)" = "45c0585a1cd7a4b2f7b200bb9dda12de" ] || { echo "ERROR: stack write failed"; exit 1; }
[ "$(md5sum /system/lib/libbt-vendor.so | cut -d' ' -f1)" = "5e5aaa761d47578262f46a3cd7452b6d" ] || { echo "ERROR: vendor lib write failed"; exit 1; }
rm -f /data/misc/bluedroid/bt_config.conf /data/misc/bluedroid/bt_config.bak
rm /data/local/tmp/bluetooth.default.ugoos.so /data/local/tmp/libbt-vendor.ugoos.so
echo "Broadcom Bluetooth stack installed (Tinker stack saved as bluetooth.default.so.tinker) - rebooting"
reboot
