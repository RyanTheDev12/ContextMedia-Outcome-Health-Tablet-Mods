#!/system/bin/sh
D=/dev/block/platform/ff0f0000.rksdmmc/by-name/metadata
ls -l $D
case "$(ls -l $D)" in *mmcblk0p11) ;; *) echo "metadata is not mmcblk0p11 - stopping"; exit 1 ;; esac
umount /metadata 2>/dev/null
dd if=/data/local/tmp/metadata.img of=$D bs=1048576 && sync && echo "metadata partition restored"
rm /data/local/tmp/metadata.img
echo "rebooting"; reboot
