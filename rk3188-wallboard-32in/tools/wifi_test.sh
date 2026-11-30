#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
dmesg -c > /dev/null
echo "== before: $(echo $(ls /sys/class/net))"
echo 1 > /sys/class/rkwifi/driver && echo "wrote 1 to /sys/class/rkwifi/driver"
sleep 6
echo "== after:  $(echo $(ls /sys/class/net))"
dmesg | grep -iE 'Realtek|RTL871X: (rtl8723bu|module)|wlan0|8723BU'
svc wifi disable; sleep 2; svc wifi enable; sleep 15
echo "== supplicant: $(getprop init.svc.rtw_suppl_con)"
dumpsys wifi | grep -m3 -iE 'Wi-Fi is|mWifiState|curState'
logcat -d -v brief -s WifiHW wpa_supplicant WifiMonitor | grep -iE 'error|fail|unable|connected|CTRL-EVENT|Supplicant' | grep -v '^$'
