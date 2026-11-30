#!/system/bin/sh
for n in com.android.systemui com.android.launcher3; do
  p=$(pidof $n); echo "===== $n pid=$p"
  [ -n "$p" ] && debuggerd -b $p 2>&1 | grep -A30 -E '"RenderThread"|"main"' | head -80
done
echo "===== props"; getprop | grep -i -E "hwui|egl|opengl|sf\."
echo "===== test: disable dirty regions / preserved swap, restart UI"
setprop debug.hwui.render_dirty_regions false
setprop debug.hwui.swap_with_damage false
setprop debug.hwui.use_buffer_age false
stop; sleep 2; start
sleep 60
for n in com.android.systemui com.android.launcher3; do p=$(pidof $n); echo "== after: $n pid=$p"; done
top -n 1 -m 8
logcat -d -v time | grep -E "ANR in|Displayed|BOOT_COMPLETED|Boot is finished|bootanim" | tail -20
