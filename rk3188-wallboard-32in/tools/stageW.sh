#!/system/bin/sh
# usage: stageW.sh <hwrotation 90|180|270>
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
R=$1; [ -z "$R" ] && R=90
mount -o remount,rw /system && echo "system rw"
cat /data/local/tmp/install-recovery-wb.sh > /system/bin/install-recovery.sh
chmod 755 /system/bin/install-recovery.sh; chown root:shell /system/bin/install-recovery.sh
# rewrite build.prop with the requested panel rotation (no sed on Lollipop toolbox)
: > /data/local/tmp/bp.new
while IFS= read -r l; do case "$l" in ro.sf.hwrotation=*) echo "ro.sf.hwrotation=$R" ;; *) echo "$l" ;; esac; done < /system/build.prop >> /data/local/tmp/bp.new
cat /data/local/tmp/bp.new > /system/build.prop; chmod 644 /system/build.prop
grep hwrotation /system/build.prop
sync; mount -o remount,ro /system && echo "system ro"
if [ "$R" = "180" ]; then settings put system accelerometer_rotation 0; settings put system user_rotation 0; echo "auto-rotate off (fixed landscape)"; else settings put system accelerometer_rotation 1; fi
echo "rebooting..."
reboot
