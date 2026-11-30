@echo off
REM Run while on boot_debug_krnl.img (after step 3). Reports SELinux mode, mounts, input + Wi-Fi detection.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\check.sh /dev/check.sh
%ADB% shell "/system/bin/sh /dev/check.sh" > check_log.txt 2>&1
type check_log.txt
pause
