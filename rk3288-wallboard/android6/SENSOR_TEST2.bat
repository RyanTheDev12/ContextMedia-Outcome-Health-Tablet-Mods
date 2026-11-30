@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\sensor_test2.sh /data/local/tmp/sensor_test2.sh
echo 60 seconds: portrait for 20s, landscape one way for 20s, landscape the other way for 20s.
%ADB% shell "sh /data/local/tmp/sensor_test2.sh" > logs\sensor_test2.txt 2>&1
echo Saved to logs\sensor_test2.txt
pause
