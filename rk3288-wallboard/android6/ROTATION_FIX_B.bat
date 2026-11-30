@echo off
REM Rotation fix variant B: panel rotation off + sensor axes turned 90 degrees (B).
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\sensors_B.so /data/local/tmp/sensors_B.so
%ADB% push tools\rot_fix.sh /data/local/tmp/rot_fix.sh
%ADB% shell "sh /data/local/tmp/rot_fix.sh B"
pause
