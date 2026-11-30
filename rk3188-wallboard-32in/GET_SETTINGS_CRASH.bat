@echo off
REM Opens Settings ^> About device on the wallboard and saves the crash log to settings_crash_log.txt
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\settings_crash.sh /data/local/tmp/settings_crash.sh
%ADB% shell "/system/bin/sh /data/local/tmp/settings_crash.sh" > settings_crash_log.txt 2>&1
echo Saved to settings_crash_log.txt
pause
