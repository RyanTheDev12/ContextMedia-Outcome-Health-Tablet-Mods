@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\libGLES_mali.so /data/local/tmp/libGLES_mali.so
%ADB% push tools\fix_gl.sh /data/local/tmp/fix_gl.sh
%ADB% shell "sh /data/local/tmp/fix_gl.sh"
pause
