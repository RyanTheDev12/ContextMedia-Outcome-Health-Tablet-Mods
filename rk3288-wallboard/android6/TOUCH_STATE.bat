@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\touch_state.sh /data/local/tmp/touch_state.sh
%ADB% shell "sh /data/local/tmp/touch_state.sh" > logs\touch_state.txt 2>&1
echo Saved
pause
