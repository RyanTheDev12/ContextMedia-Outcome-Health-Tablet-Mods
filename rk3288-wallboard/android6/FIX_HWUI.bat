@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\libhwui.so /data/local/tmp/libhwui.so
%ADB% push tools\fix_hwui.sh /data/local/tmp/fix_hwui.sh
%ADB% shell "sh /data/local/tmp/fix_hwui.sh"
pause
