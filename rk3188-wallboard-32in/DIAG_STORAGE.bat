@echo off
REM Collects storage info from the wallboard into storage_log.txt
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\diag_storage.sh /data/local/tmp/diag_storage.sh
%ADB% shell "/system/bin/sh /data/local/tmp/diag_storage.sh" > storage_log.txt 2>&1
echo Saved to storage_log.txt
pause
