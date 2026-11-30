@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
if not exist logs mkdir logs
%ADB% wait-for-device
%ADB% push tools\diag_hwui.sh /data/local/tmp/diag_hwui.sh
echo Running (about 90 seconds; the screen may restart)...
%ADB% shell "sh /data/local/tmp/diag_hwui.sh" > logs\diag_hwui.txt 2>&1
echo Saved to logs\diag_hwui.txt
pause
