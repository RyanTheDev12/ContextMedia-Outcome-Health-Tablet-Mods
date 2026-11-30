@echo off
REM Rotation fix variant A: panel rotation off + sensor axes turned 90 degrees (A).
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\sensors_A.so /data/local/tmp/sensors_A.so
%ADB% push tools\rot_fix.sh /data/local/tmp/rot_fix.sh
%ADB% shell "sh /data/local/tmp/rot_fix.sh A"
pause
