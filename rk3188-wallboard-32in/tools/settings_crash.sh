#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
logcat -c
am start -n 'com.android.settings/.Settings$DeviceInfoSettingsActivity'
sleep 5
echo "== crash"; logcat -d -b crash 2>&1
echo "== main"; logcat -d -v brief AndroidRuntime:* ActivityManager:W System.err:* DEBUG:* *:E 2>&1
echo "== musicscreen"; settings get system screen_off_timeout; settings list system 2>&1 | grep -i -e timeout -e rotation
echo DONE
