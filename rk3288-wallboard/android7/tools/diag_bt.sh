#!/system/bin/sh
echo "== libs"; ls -l /system/lib/libbt-vendor* ; md5sum /system/lib/libbt-vendor*
echo "== rfkill"; for r in /sys/class/rfkill/*; do echo "$r: $(cat $r/name) $(cat $r/type) state=$(cat $r/state)"; done
echo "== ttyS"; ls -l /dev/ttyS*
echo "== conf"; cat /system/etc/bluetooth/bt_vendor.conf
echo "== props"; getprop | grep -iE 'blue|bt\.|wifi.chip|rtk'
echo "== dmesg"; dmesg | grep -iE 'rfkill|bt_|bluetooth|BT |ttyS0|uart' | tail -40
echo "== logcat"; logcat -d | grep -iE 'bt_|bluetooth|bt-vendor|hw_config|upio|vnd|hci|rtk' | tail -150
