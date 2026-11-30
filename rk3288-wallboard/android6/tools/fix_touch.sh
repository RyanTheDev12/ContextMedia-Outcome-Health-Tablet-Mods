#!/system/bin/sh
mount -o remount,rw /system && echo "system rw"
cat /data/local/tmp/Vendor_2575_Product_7317.idc > /system/usr/idc/Vendor_2575_Product_7317.idc && chmod 644 /system/usr/idc/Vendor_2575_Product_7317.idc && echo "touch config installed"
sync; mount -o remount,ro /system && echo "system ro"
echo "rebooting"; reboot
