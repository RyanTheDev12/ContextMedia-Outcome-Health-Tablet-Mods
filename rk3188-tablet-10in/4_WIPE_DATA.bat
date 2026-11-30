@echo off
REM Step 4: run while the tablet is booted on boot_debug_krnl.img. Wipes old KitKat /data and /cache, then reboots to loader mode.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\wipe.sh /dev/wipe.sh
%ADB% shell "/system/bin/sh /dev/wipe.sh"
echo.
echo If you saw WIPED, the tablet is going into loader mode. Continue with step 5 in README.
pause
