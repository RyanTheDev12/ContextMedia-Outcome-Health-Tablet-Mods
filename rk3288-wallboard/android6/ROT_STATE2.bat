@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\rot_state2.sh /data/local/tmp/rot_state2.sh
%ADB% shell "sh /data/local/tmp/rot_state2.sh" > logs\rot_state2.txt 2>&1
echo Saved
pause
