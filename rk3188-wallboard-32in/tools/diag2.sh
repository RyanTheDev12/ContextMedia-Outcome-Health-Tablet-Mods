#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
logcat -c; dmesg -c > /dev/null
echo "######## WIFI"
svc wifi disable; sleep 2; svc wifi enable; sleep 15
echo "chip=$(cat /sys/class/rkwifi/chip) driver=$(cat /sys/class/rkwifi/driver 2>&1) power=$(cat /sys/class/rkwifi/power 2>&1)"
echo "net: $(echo $(ls /sys/class/net))"
echo "wifi props:"; getprop | grep -iE 'wlan|wifi|rtw|supplicant'
echo "usb devices:"; for d in /sys/bus/usb/devices/*; do [ -f $d/idVendor ] && echo "  $(basename $d) $(cat $d/idVendor):$(cat $d/idProduct) $(cat $d/product 2>/dev/null)"; done
echo "usb drivers:"; ls /sys/bus/usb/drivers
echo "lsmod:"; lsmod
ls -l /system/lib/wlan.ko /system/etc/firmware/rtl8723b* /system/bin/wpa_supplicant_rtl 2>&1
echo "-- logcat wifi"; logcat -d -v brief | grep -iE 'wifi|wlan|rtw|supplicant|8723|RkWifi|insmod|firmware' | grep -v avc
echo "-- dmesg wifi"; dmesg | grep -iE 'wifi|wlan|rtl|8723|usb|rtw|sdio' | grep -v avc
echo "######## SENSORS / ROTATION"
echo "settings: accel_rotation=$(settings get system accelerometer_rotation) user_rotation=$(settings get system user_rotation)"
ls -l /system/lib/hw/sensors* ; ls -lZ /dev/mma8452_daemon /dev/*sensor* /dev/input/event3 2>&1
dumpsys sensorservice | grep -m25 -E 'Sensor|handle|active|Accelerometer|vendor|connections'
echo "-- gsensor raw events (5s, needs a listener; may be empty):"; getevent -c 20 /dev/input/event3 &
sleep 5; kill $! 2>/dev/null
echo "-- logcat sensors"; logcat -d -v brief | grep -iE 'sensor|accel|gsensor|mma|orient|rotation|WindowOrientation' | grep -v avc | head -60
echo "-- dmesg sensors"; dmesg | grep -iE 'gsensor|bma|sensor|mma' | head -20
echo DONE
