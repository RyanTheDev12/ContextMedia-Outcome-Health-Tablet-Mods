@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\verify.sh /dev/verify.sh
%ADB% shell "/system/bin/sh /dev/verify.sh" > verify_log.txt 2>&1
type verify_log.txt
pause
