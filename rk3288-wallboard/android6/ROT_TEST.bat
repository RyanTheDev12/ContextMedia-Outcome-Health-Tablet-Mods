@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
if not exist logs mkdir logs
%ADB% wait-for-device
%ADB% push tools\rot_test.sh /data/local/tmp/rot_test.sh
echo Auto-rotate is now ON. For the next 60 seconds:
echo   0-20s: leave it in its normal portrait position
echo  20-40s: turn it to landscape one way
echo  40-60s: turn it to landscape the other way
%ADB% shell "sh /data/local/tmp/rot_test.sh" > logs\rot_test.txt 2>&1
echo Saved to logs\rot_test.txt
pause
