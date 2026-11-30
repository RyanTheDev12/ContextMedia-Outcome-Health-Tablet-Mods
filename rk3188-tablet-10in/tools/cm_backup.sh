#!/system/bin/sh
# Runs ON the tablet as root. Read-only on the eMMC: dd only reads partitions.
OUT=/sdcard/cm_backup
mkdir -p $OUT
id > $OUT/whoami.txt
for n in misc kernel boot recovery backup metadata kpanic system userdata; do
  dev=""
  for d in /dev/block/platform/*/by-name/$n /dev/block/by-name/$n; do [ -e "$d" ] && dev=$d; done
  if [ -n "$dev" ]; then
    echo "Backing up $n ($dev)..."
    dd if=$dev of=$OUT/$n.img bs=1048576
  else
    echo "MISSING $n" >> $OUT/errors.txt
  fi
done
# Raw start of the eMMC (Rockchip parameter block + bootloader) up to the first partition
start=$(cat /sys/block/mmcblk0/mmcblk0p1/start)
echo "p1 start sector: $start" > $OUT/head_info.txt
dd if=/dev/block/mmcblk0 of=$OUT/emmc_head.img bs=512 count=$start
cat /proc/cmdline > $OUT/cmdline.txt
dmesg > $OUT/dmesg.txt
cat /proc/config.gz > $OUT/kernel_config.gz 2>/dev/null
cat /proc/partitions > $OUT/partitions.txt
ls -l $OUT > $OUT/listing.txt
echo DONE > $OUT/DONE
