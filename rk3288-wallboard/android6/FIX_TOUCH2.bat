@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\libandroid_servers.so /data/local/tmp/libandroid_servers.so
%ADB% push tools\fix_touch2.sh /data/local/tmp/fix_touch2.sh
%ADB% shell "sh /data/local/tmp/fix_touch2.sh"
pause
