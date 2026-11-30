#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
rm -f "/data/local/tmp/TVM Player_5.apk" "/data/local/tmp/TVM-Player_5.apk"
echo "== df"; df
echo "== du /data/*"; du -s /data/* 2>&1
echo "== du media/app/dalvik"; du -s /data/media/* /data/media/0/* /data/app/* /data/dalvik-cache/* 2>&1
echo "== by-name"; ls -l /dev/block/platform/emmc/by-name/
echo "== mnt"; ls -l /mnt /storage 2>&1
echo "== mounts"; cat /proc/mounts
echo "== fstab"; cat /fstab.* 2>&1
echo "== init storage lines"; grep -n -i -e storage -e sdcard -e EXTERNAL -e internal_sd /init*.rc 2>&1
echo "== storage_list"; ls -l /system/etc/storage_list.xml 2>&1
echo "== props"; getprop | grep -i -e vold -e storage -e sdcard -e emulated
echo "== vold log"; logcat -d -s Vold:* VoldConnector:* MountService:* StorageManager:* 2>&1
echo "== vold list"; vdc volume list 2>&1
echo DONE
