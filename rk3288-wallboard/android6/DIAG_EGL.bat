@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\diag_egl.sh /data/local/tmp/diag_egl.sh
echo Running (about 90 seconds)...
%ADB% shell "sh /data/local/tmp/diag_egl.sh" > logs\diag_egl.txt 2>&1
echo Saved to logs\diag_egl.txt
pause
