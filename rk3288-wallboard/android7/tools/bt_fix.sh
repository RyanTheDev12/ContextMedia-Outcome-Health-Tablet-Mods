#!/system/bin/sh
grep -q "cmkit@wallboard" /proc/version || { echo "STOP: not the cmkit Android 7 wallboard"; exit 1; }
GOT=$(md5sum /data/local/tmp/libbt-vendor_bcm.so | cut -d' ' -f1)
[ "$GOT" = "2e6e0ce21d387aa2edb401356faea990" ] || { echo "STOP: copy damaged ($GOT)"; exit 1; }
mount -o rw,remount /system || { echo "STOP: cannot remount /system"; exit 1; }
[ -f /system/lib/libbt-vendor_uart.so.rtk ] || cp /system/lib/libbt-vendor_uart.so /system/lib/libbt-vendor_uart.so.rtk
for f in libbt-vendor_uart.so libbt-vendor.so; do
  cp /data/local/tmp/libbt-vendor_bcm.so /system/lib/$f && chmod 644 /system/lib/$f && chown root:root /system/lib/$f
done
sync
for f in libbt-vendor_uart.so libbt-vendor.so; do
  [ "$(md5sum /system/lib/$f | cut -d' ' -f1)" = "2e6e0ce21d387aa2edb401356faea990" ] || { echo "ERROR: $f write failed"; exit 1; }
done
rm /data/local/tmp/libbt-vendor_bcm.so
echo "Broadcom Bluetooth library installed (Realtek one saved as libbt-vendor_uart.so.rtk) - rebooting"
reboot
