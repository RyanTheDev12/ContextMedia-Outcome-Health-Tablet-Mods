#!/system/bin/sh
getprop | grep -E "hwrotation|einit|hdmirotation|rotation"
dumpsys display | grep -E "DisplayDeviceInfo|rotation|mOverrideDisplayInfo|mBaseDisplayInfo" | cut -c1-400 | head -8
dumpsys window | grep -E "mRotation=|init=|mProposed"
dumpsys SurfaceFlinger | grep -A3 "+ DisplayDevice"
wm size
