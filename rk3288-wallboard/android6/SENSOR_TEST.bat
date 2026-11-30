@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\sensor_test.sh /data/local/tmp/sensor_test.sh
echo For the next 25 seconds keep tilting / turning the board.
%ADB% shell "sh /data/local/tmp/sensor_test.sh" > logs\sensor_test.txt 2>&1
echo Saved to logs\sensor_test.txt
pause
