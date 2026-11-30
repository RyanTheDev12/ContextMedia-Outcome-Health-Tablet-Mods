#!/system/bin/sh
# Poster displays: screen stays on until turned off by the Screen Off app, Fully, or Home Assistant.
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
echo "before: $(cat /data/local/blsleep.conf 2>/dev/null) | screen_off_timeout=$(settings get system screen_off_timeout) | stay_on=$(settings get global stay_on_while_plugged_in) | $(dumpsys power | grep mWakefulness=)"
echo "TIMEOUT=0" > /data/local/blsleep.conf            # no idle sleep from the backlight script
settings put system screen_off_timeout 2147483647        # Android never times out on its own
settings put global stay_on_while_plugged_in 7           # stay awake while powered (power button / Fully / HA still turn it off)
settings put secure screensaver_enabled 0                # no Daydream
settings put secure screensaver_activate_on_dock 0
settings put secure screensaver_activate_on_sleep 0
stop flash_recovery; sleep 1; start flash_recovery     # restart screen sleep so it reads TIMEOUT=0 now
sleep 2
echo "after:  $(cat /data/local/blsleep.conf) | screen_off_timeout=$(settings get system screen_off_timeout) | stay_on=$(settings get global stay_on_while_plugged_in) | screen sleep: $(getprop init.svc.flash_recovery)"
echo DONE
