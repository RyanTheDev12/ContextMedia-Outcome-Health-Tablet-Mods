#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
[ "$(getprop ro.board.platform)" = "rk3188" ] || { echo "STOP: this script is only for RK3188 tablets/wallboards (this is $(getprop ro.board.platform))"; exit 1; }
echo "formatting 27 GB user partition as FAT32..."
vdc volume unmount /mnt/internal_sd >/dev/null 2>&1
if vdc volume format /mnt/internal_sd | grep -q "^200"; then echo "format OK (vold)"
else echo "vold format failed, using newfs_msdos"; newfs_msdos -F 32 -O android -c 64 /dev/block/mmcblk0p11 || { echo "FORMAT FAILED"; exit 1; }; fi
vdc volume mount /mnt/internal_sd
sleep 2; df | grep -e Filesystem -e internal_sd
echo "rebooting..."; reboot
