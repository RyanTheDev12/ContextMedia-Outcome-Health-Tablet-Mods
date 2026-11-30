@echo off
REM Records what happens when Fully turns the screen off. Run it, then turn the screen off from Fully/HA when told.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\diag_fully_off.sh /data/local/tmp/diag_fully_off.sh
echo Recording... turn the screen OFF from Fully or Home Assistant now (you have 25 seconds).
%ADB% shell "/system/bin/sh /data/local/tmp/diag_fully_off.sh" > fully_off_log.txt 2>&1
echo Saved to fully_off_log.txt
pause
