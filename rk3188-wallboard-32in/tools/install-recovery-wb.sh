#!/system/bin/sh
# Wallboard boot hook (run by init as root, service flash_recovery).
# 1) start the built-in Realtek RTL8723BU Wi-Fi driver the way the stock firmware did
echo 1 > /sys/class/rkwifi/driver
# 2) screen sleep loop (never returns)
exec /system/bin/sh /system/bin/blsleep.sh
