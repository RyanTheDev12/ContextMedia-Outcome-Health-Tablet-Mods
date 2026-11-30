@echo off
REM Formats the wallboards 27 GB user partition (mmcblk0p11) as FAT32 so it becomes internal storage.
REM That partition currently holds no filesystem. Apps, settings and /data are not touched.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
echo This will FORMAT the wallboards 27 GB internal storage partition.
choice /M "Continue"
if errorlevel 2 exit /b
%ADB% wait-for-device
%ADB% push tools\format_p11.sh /data/local/tmp/format_p11.sh
%ADB% shell "/system/bin/sh /data/local/tmp/format_p11.sh"
pause
