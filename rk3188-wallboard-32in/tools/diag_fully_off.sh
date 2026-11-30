#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
snap() {
  echo "== $1"
  echo "backlight: $(cat /sys/class/backlight/rk28_bl/brightness) / bl_power: $(cat /sys/class/backlight/rk28_bl/bl_power 2>/dev/null)"
  echo "fb0 blank: $(cat /sys/class/graphics/fb0/blank 2>/dev/null)"
  dumpsys power | grep -i -E "mWakefulness|mScreenOn|Display Power|mDisplayReady|mHoldingDisplay|SCREEN_|mScreenBrightnessSetting|mScreenOffTimeout|mUserActivityTimeout|mBrightness"
  dumpsys display | grep -i -E "mState|mScreenState|mActualBacklight|mPendingRequest|mPowerState" | head -12
  settings get system screen_brightness
}
logcat -c
snap BEFORE
echo ">>> NOW turn the screen OFF from Fully / Home Assistant (you have 25 seconds)"
sleep 25
snap AFTER_OFF
echo "== logcat"
logcat -d -v brief | grep -i -E "power|display|lights|fully|brightness|devicepolicy|lockNow|goToSleep|screen" | tail -120
echo "== device admins"; dumpsys device_policy | grep -i -E "admin|ComponentInfo" | head
echo "== fully pkg"; pm list packages | grep -i fully
echo DONE
