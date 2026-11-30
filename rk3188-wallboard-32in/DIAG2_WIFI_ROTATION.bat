@echo off
REM Collects Wi-Fi + rotation diagnostics (about 25 s). Wallboard can stay in landscape.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\diag2.sh /data/local/tmp/diag2.sh
echo Collecting... (~25 seconds)
%ADB% shell "/system/bin/sh /data/local/tmp/diag2.sh" > diag2_log.txt 2>&1
echo Saved diag2_log.txt
pause
