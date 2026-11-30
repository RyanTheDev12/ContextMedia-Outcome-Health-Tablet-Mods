@echo off
REM Writes the new boot image (mounts the 27 GB internal storage) straight to the boot partition, then reboots.
REM Undo: same thing with images\_previous\boot_krnl.img, or flash it in RKDevTool.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push images\boot_krnl.img /data/local/tmp/boot_krnl.img
%ADB% push tools\flash_boot.sh /data/local/tmp/flash_boot.sh
%ADB% shell "/system/bin/sh /data/local/tmp/flash_boot.sh"
echo.
echo When the wallboard is back up, run:  ..\adb.exe shell df
pause
