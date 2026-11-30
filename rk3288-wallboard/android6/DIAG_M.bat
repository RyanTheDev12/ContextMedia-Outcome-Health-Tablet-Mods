@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
if not exist logs mkdir logs
%ADB% wait-for-device
%ADB% push tools\diag_m.sh /data/local/tmp/diag_m.sh
%ADB% shell "sh /data/local/tmp/diag_m.sh" > logs\diag_m.txt 2>&1
echo Saved to logs\diag_m.txt
pause
