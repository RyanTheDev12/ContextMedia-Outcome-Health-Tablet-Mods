#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
[ "$(getprop ro.board.platform)" = "rk3188" ] || { echo "STOP: this script is only for RK3188 tablets/wallboards (this is $(getprop ro.board.platform))"; exit 1; }
F=/data/local/tmp/boot_krnl.img
set -- $(md5 $F); [ "$1" = "9fb60e9db7418484b78e527b78b1b4df" ] || { echo "CHECKSUM MISMATCH ($1) - not flashing"; exit 1; }
echo "checksum OK"
dd if=$F of=/dev/block/platform/emmc/by-name/boot bs=4096 && sync && echo "boot partition written"
dd if=/dev/block/platform/emmc/by-name/boot of=/data/local/tmp/rb.img bs=1117444 count=1 2>/dev/null; set -- $(md5 /data/local/tmp/rb.img); rm /data/local/tmp/rb.img; [ "$1" = "9fb60e9db7418484b78e527b78b1b4df" ] && echo "readback OK" || { echo "READBACK MISMATCH"; exit 1; }
rm $F
echo "rebooting..."; reboot
