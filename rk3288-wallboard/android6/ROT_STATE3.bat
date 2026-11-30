@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\rot_state3.sh /data/local/tmp/rot_state3.sh
%ADB% shell "sh /data/local/tmp/rot_state3.sh" > logs\rot_state3.txt 2>&1
echo Saved
pause
