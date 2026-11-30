@echo off
REM Installs screen-sleep v3 (no busybox) on an already-flashed device and restarts it.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\blsleep.sh /data/local/tmp/blsleep.sh
%ADB% push tools\update_sleep.sh /data/local/tmp/update_sleep.sh
%ADB% shell "/system/bin/sh /data/local/tmp/update_sleep.sh"
pause
