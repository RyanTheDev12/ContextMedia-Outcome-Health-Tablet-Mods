#!/system/bin/sh
getprop | grep -E "hwrotation|orientation|rotation|lcd_density|fakerotation"
grep -E "hwrotation|density" /system/build.prop
dumpsys SurfaceFlinger | grep -i -E "orientation|hwrotation|Display\[|0x|w/h|transform" | head -15
wm size; wm density
