#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
echo "== init patched for permissive: $(grep -c ttyFIQ0 /init) (>=1 = yes)"
echo "== SELinux enforce file: $(cat /sys/fs/selinux/enforce)  (0 = permissive)"
echo "== system partition build:"; grep -E 'ro.build.display.id|ro.build.version.release' /system/build.prop
echo DONE
