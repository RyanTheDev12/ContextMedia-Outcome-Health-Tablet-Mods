#!/system/bin/sh
mount -o rw,remount /system || exit 1
[ -f /system/lib/hw/bluetooth.default.so.tinker ] && cp /system/lib/hw/bluetooth.default.so.tinker /system/lib/hw/bluetooth.default.so
[ -f /system/lib/libbt-vendor_uart.so.rtk ] && cp /system/lib/libbt-vendor_uart.so.rtk /system/lib/libbt-vendor_uart.so
sync; echo "Tinker Bluetooth restored - rebooting"; reboot
