@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\framework-res.apk /data/local/tmp/framework-res.apk
%ADB% push tools\fix_rot.sh /data/local/tmp/fix_rot.sh
%ADB% shell "sh /data/local/tmp/fix_rot.sh"
pause
