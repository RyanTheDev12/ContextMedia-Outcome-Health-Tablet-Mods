#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
echo "== Android: $(getprop ro.build.version.release)  build: $(getprop ro.build.display.id)  model: $(getprop ro.product.model)"
echo "== SELinux: $(getenforce)"
echo "== mounts:"; mount | grep -E ' /system | /data | /cache '
echo "== input devices:"; grep -E '^N: Name' /proc/bus/input/devices
echo "== wifi chip: $(cat /sys/class/rkwifi/chip 2>/dev/null)  net: $(ls /sys/class/net)"
echo "== services:"; getprop | grep -E 'init.svc\.(adbd|vold|netd|logd|servicemanager|flash_recovery)'
echo DONE
