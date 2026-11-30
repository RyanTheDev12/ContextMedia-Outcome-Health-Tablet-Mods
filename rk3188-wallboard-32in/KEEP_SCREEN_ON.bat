@echo off
REM Poster wallboards: keep the screen on until turned off by the Screen Off app, Fully or Home Assistant.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
set IP=
set /p IP=Wallboard IP for network ADB (blank if USB): 
if not "%IP%"=="" %ADB% connect %IP%:5555
%ADB% wait-for-device
%ADB% push tools\keep_on.sh /data/local/tmp/keep_on.sh
%ADB% shell "/system/bin/sh /data/local/tmp/keep_on.sh"
if not "%IP%"=="" %ADB% disconnect %IP%:5555
pause
