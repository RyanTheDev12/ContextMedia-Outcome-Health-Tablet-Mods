@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\touch_state2.sh /data/local/tmp/touch_state2.sh
%ADB% shell "sh /data/local/tmp/touch_state2.sh" > logs\touch_state2.txt 2>&1
echo Saved
pause
