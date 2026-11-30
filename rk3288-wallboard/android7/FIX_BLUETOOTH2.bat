@echo off
cd /d "%~dp0"
set ADB="%~dp0..\..\adb.exe"
echo Installing standard Broadcom Bluetooth stack (from Ugoos RK3288 Android 7.1.2)...
%ADB% wait-for-device
%ADB% root
timeout /t 3 >nul
%ADB% wait-for-device
%ADB% push tools\bluetooth.default.ugoos.so /data/local/tmp/bluetooth.default.ugoos.so || goto fail
%ADB% push tools\libbt-vendor.ugoos.so /data/local/tmp/libbt-vendor.ugoos.so || goto fail
%ADB% push tools\bt_fix2.sh /data/local/tmp/bt_fix2.sh || goto fail
%ADB% shell sh /data/local/tmp/bt_fix2.sh
pause
exit /b 0
:fail
echo STOPPED: copy failed, nothing changed.
pause
