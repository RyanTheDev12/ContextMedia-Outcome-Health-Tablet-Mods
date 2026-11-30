#!/system/bin/sh
# Runs ON the wallboard as root. Read-only: dd only reads partitions.
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
OUT=/sdcard/rk_backup
rm -rf $OUT; mkdir -p $OUT
id > $OUT/whoami.txt
for n in uboot misc resource kernel boot recovery backup metadata kpanic radical_update system userdata; do
  dev=/dev/block/platform/ff0f0000.rksdmmc/by-name/$n
  [ -e $dev ] || for d in /dev/block/platform/*/by-name/$n /dev/block/by-name/$n; do [ -e "$d" ] && dev=$d; done
  if [ -e "$dev" ]; then echo "Backing up $n ($dev)..."; dd if=$dev of=$OUT/$n.img bs=1048576
  else echo "MISSING $n" >> $OUT/errors.txt; fi
done
start=$(cat /sys/block/mmcblk0/mmcblk0p1/start)
echo "p1 start sector: $start" > $OUT/head_info.txt
dd if=/dev/block/mmcblk0 of=$OUT/emmc_head.img bs=512 count=$start
cat /proc/cmdline > $OUT/cmdline.txt
dmesg > $OUT/dmesg.txt
cat /proc/config.gz > $OUT/kernel_config.gz 2>/dev/null
cat /proc/partitions > $OUT/partitions.txt
ls -l /dev/block/platform/*/by-name/ > $OUT/by-name.txt
ls -lR /system/lib/hw /system/lib/egl /system/lib/modules /system/vendor /system/etc/firmware > $OUT/hw_files.txt 2>&1
cat /sys/kernel/debug/mali/version /sys/devices/*/gpuinfo 2>/dev/null > $OUT/gpu.txt
for f in /sys/class/graphics/fb0/*; do [ -f $f ] && echo "$f: $(cat $f 2>/dev/null)"; done > $OUT/fb0.txt
ls -l $OUT > $OUT/listing.txt
echo DONE > $OUT/DONE
