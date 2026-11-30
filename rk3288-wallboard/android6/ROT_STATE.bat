@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\rot_state.sh /data/local/tmp/rot_state.sh
%ADB% shell "sh /data/local/tmp/rot_state.sh" > logs\rot_state.txt 2>&1
type logs\rot_state.txt
pause
