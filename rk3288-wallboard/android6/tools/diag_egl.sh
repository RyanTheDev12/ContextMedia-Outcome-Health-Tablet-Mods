#!/system/bin/sh
setprop debug.egl.callstack 1
logcat -c
stop; sleep 2; start
sleep 75
logcat -d -v brief | grep -B2 -A30 "validate_display" | head -150
