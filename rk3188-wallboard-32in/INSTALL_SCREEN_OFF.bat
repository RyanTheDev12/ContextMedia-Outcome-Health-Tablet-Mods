@echo off
REM Installs screen-sleep v4 and the "Screen Off" app. Tap its icon to turn the screen off; touch the screen to wake it.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% install -r tools\ScreenOff.apk
%ADB% push tools\blsleep.sh /data/local/tmp/blsleep.sh
%ADB% push tools\update_sleep.sh /data/local/tmp/update_sleep.sh
%ADB% shell "/system/bin/sh /data/local/tmp/update_sleep.sh"
echo.
echo Now find "Screen Off" in the app drawer and drag it to the home screen.
pause
