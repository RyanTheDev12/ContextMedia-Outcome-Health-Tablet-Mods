#!/bin/bash
set -e
W=$HOME/work; T=$HOME/tools; OUT=$W/out; mkdir -p $OUT
SS=$HOME/mnt/platform-tools/cm10_backup/cm_backup/system.img
IMG=$OUT/system.img
cp $W/donor/Image/system.img $IMG
rm -rf $W/sfw; mkdir -p $W/sfw/etc $W/sfw/vendor
debugfs -R "rdump /etc/firmware $W/sfw/etc" $SS >/dev/null 2>&1
debugfs -R "rdump /vendor/firmware $W/sfw/vendor" $SS >/dev/null 2>&1
printf 'u:object_r:system_file:s0\0' > $W/label.bin
C=$W/cmds.txt; : > $C
put(){ # host_file dest_path
  echo "rm \"$2\"" >> $C; echo "write \"$1\" \"$2\"" >> $C
  echo "sif \"$2\" uid 0" >> $C; echo "sif \"$2\" gid 0" >> $C; echo "sif \"$2\" mode 0100644" >> $C
  echo "ea_set -f $W/label.bin \"$2\" security.selinux" >> $C; }
# 1) graphics: stock r4p0 Mali stack + stock gralloc/hwcomposer/gpu HAL
echo 'rm /lib/egl/libGLES_mali.so' >> $C
printf '0 1 mali\n' > $W/egl.cfg; put $W/egl.cfg /lib/egl/egl.cfg
for f in libEGL_mali.so libGLESv1_CM_mali.so libGLESv2_mali.so; do put $W/slib/lib/egl/$f /lib/egl/$f; done
put $W/slib/lib/libMali.so /lib/libMali.so; put $W/slib/lib/libUMP.so /lib/libUMP.so
for f in gralloc.rk30board.so hwcomposer.rk30board.so gpu.rk30board.so; do put $W/slib/lib/hw/$f /lib/hw/$f; done
# 2) kernel modules matching the stock 3.0.36+ kernel
for f in $W/slib/lib/modules/*; do put $f /lib/modules/$(basename $f); done
# 3) Wi-Fi / BT firmware from stock (AP6335)
for f in $W/sfw/etc/firmware/*; do put $f /etc/firmware/$(basename $f); done
for f in $W/sfw/vendor/firmware/*; do put $f /vendor/firmware/$(basename $f); done
# 4) build.prop: tablet density + model
debugfs -R "dump /build.prop $W/build.prop" $IMG >/dev/null 2>&1
sed -i -e 's/^ro.sf.lcd_density=.*/ro.sf.lcd_density=160/' -e 's/^ro.product.model=.*/ro.product.model=P-TAB-104-ELC-02/' -e '/^ro.product.model9=/d' \
       -e 's/^ro.build.display.id=.*/ro.build.display.id=CM10-LP5.1.1-test1/' $W/build.prop
grep -q '^persist.sys.usb.config' $W/build.prop || echo 'persist.sys.usb.config=adb' >> $W/build.prop
put $W/build.prop /build.prop
# 5) strip car-specific + stale Google apps
APPS="HCTCarTouch HCTUpdateService MTCAPKInstall MTCAVIN MTCAmpSetup MTCBackView MTCBlueTooth4 MTCCarCD MTCCivicUSBIPOD MTCControlInfo MTCControlSettings MTCDVD4 MTCDVR_IR MTCFactorySettings MTCFileBrowser4 MTCFrontView MTCIpod4 MTCMovie4 MTCMusic4 MTCNavi MTCPhoto4 MTCRadio4 MTCSYNC MTCScreenClock MTCTV MTCTpms MTCTravel4 MTCWheelStudy EasyConnected sdsdk Gmail2 Maps GoogleCalendarSyncAdapter GoogleContactsSyncAdapter GoogleEmail GooglePinyinIME OpenWnn Galaxy4 HoloSpiralWallpaper NoiseField PhaseBeam VisualizationWallpapers BasicDreams PhotoTable"
PRIV="BlueToothManager Velvet GmsCore Phonesky GoogleServicesFramework GoogleLoginService GoogleBackupTransport GoogleFeedback GoogleOneTimeInitializer GooglePartnerSetup StressTest"
P=""; for a in $APPS; do P="$P /app/$a"; done; for a in $PRIV; do P="$P /priv-app/$a"; done
python3 -I $T/dfs.py $IMG $P >> $C
debugfs -w -f $C $IMG > $W/debugfs.log 2>&1 || true
e2fsck -fy $IMG > $W/fsck.log 2>&1 || true
tail -3 $W/fsck.log
echo "cmds: $(wc -l < $C)  errors: $(grep -ciE 'error|not found|could not' $W/debugfs.log)"
