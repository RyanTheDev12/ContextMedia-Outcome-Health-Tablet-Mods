@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\libEGL.so /data/local/tmp/libEGL.so
%ADB% push tools\libhwui.so /data/local/tmp/libhwui.so
%ADB% push tools\fix_egl.sh /data/local/tmp/fix_egl.sh
%ADB% shell "sh /data/local/tmp/fix_egl.sh"
pause
