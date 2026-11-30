#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
echo "== wiping old KitKat data (/data and /cache; the 'user' storage is NOT touched)"
rm -rf /data/* /cache/* 2>/dev/null
set -- $(ls /data); echo "== remaining in /data: $# entries"
sync
echo "WIPED - rebooting to loader mode"
reboot bootloader
