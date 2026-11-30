@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\diag_init.sh /data/local/tmp/diag_init.sh
%ADB% shell "sh /data/local/tmp/diag_init.sh" > logs\diag_init.txt 2>&1
echo Saved
pause
