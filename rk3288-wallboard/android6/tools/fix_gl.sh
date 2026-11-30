#!/system/bin/sh
mount -o remount,rw /system && echo "system rw"
for p in /system/vendor/lib/egl/rk3288/libGLES_mali.so /system/vendor/lib/egl/rk3288w/libGLES_mali.so /system/vendor/lib/egl/libGLES_mali.so; do
  cat /data/local/tmp/libGLES_mali.so > $p && chmod 644 $p && echo "updated $p"
done
sync; mount -o remount,ro /system && echo "system ro"
echo "rebooting"; reboot
