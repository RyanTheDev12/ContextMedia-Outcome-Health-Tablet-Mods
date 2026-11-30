#!/bin/bash
set -e
W=$HOME/work; R=$W/stock_boot/rd; N=$W/new_rd; OUT=$W/out
rm -rf $N; cp -a $W/donor_rd $N
# drop car-unit pieces
rm -rf $N/init.hct.rc $N/mtc; sed -i '/import \/init.hct.rc/d' $N/init.rc
# stock kernel-matched ramdisk modules
cp $R/drmboot.ko $N/drmboot.ko
# keep ramdisk under the bootloader's 0x150000 initrd size: drop NAND driver + unused car tools
rm -f $N/rk30xxnand_ko.ko $N/sbin/sdtool $N/sbin/mkdosfs $N/sbin/bootwatcher; sed -i '/rk30xxnand_ko.ko/d' $N/init.rk30board.bootmode.unknown.rc
# module loading: explicit stock 3.0.36+ modules with stock Mali params
python3 - "$N/init.rk30board.rc" <<'PY'
import sys,re
p=sys.argv[1]; L=open(p).read().split('\n'); out=[]; done=False
for l in L:
    if re.match(r'\s*insmod ',l):
        if not done:
            out+=['    insmod /system/lib/modules/ump.ko.3.0.36+',
                  '    insmod /drmboot.ko',
                  '    insmod /system/lib/modules/mali.ko.3.0.36+ mali_dvfs=50,100,133,160,200,266,400 mali_init_clock=50',
                  '    insmod /system/lib/modules/rk30_mirroring.ko.3.0.36+',
                  '    insmod /system/lib/modules/rk29-ipp.ko.3.0.36+']; done=True
        continue
    out.append(l)
open(p,'w').write('\n'.join(out))
PY
# Bluetooth UART is ttyS2 on this tablet (ttyS1 on the car unit)
sed -i 's#/dev/ttyS1#/dev/ttyS2#g' $N/init.connectivity.rc
# fstab: tablet partitions (no oem, no zram)
cp $R/fstab.rk30board.bootmode.emmc $N/fstab.rk30board.bootmode.emmc
sed -i '/zram0/d;/rknand_oem/d' $N/fstab.rk30board.bootmode.unknown
# device nodes the tablet's drivers need
diff <(sort -u $R/ueventd.rk30board.rc) <(sort -u $N/ueventd.rk30board.rc) | sed -n 's/^< //p' | grep '^/' >> $N/ueventd.rk30board.rc || true
# debugging-friendly first boot: adb without authorization
sed -i 's/^ro.secure=.*/ro.secure=0/; s/^persist.sys.usb.config=.*/persist.sys.usb.config=mass_storage,adb/' $N/default.prop
grep -q '^ro.adb.secure' $N/default.prop || echo 'ro.adb.secure=0' >> $N/default.prop
# pack ramdisk + boot.img (stock kernel, stock header layout)
(cd $N && find . | sort | cpio -o -H newc -R 0:0 2>/dev/null | gzip -9n) > $W/new_ramdisk.gz
rm -rf $W/new_boot; mkdir $W/new_boot; cp $W/stock_boot/kernel $W/stock_boot/hdr.json $W/new_boot/; cp $W/new_ramdisk.gz $W/new_boot/ramdisk
python3 -I $HOME/tools/bootimg.py pack $W/new_boot $OUT/boot.img
RS=$(stat -c%s $W/new_ramdisk.gz); echo "ramdisk $RS bytes (limit 1376256, stock 1122104)"; [ $RS -le 1376256 ] || { echo RAMDISK TOO BIG; exit 1; }
