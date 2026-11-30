@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\Vendor_2575_Product_7317.idc /data/local/tmp/Vendor_2575_Product_7317.idc
%ADB% push tools\fix_touch.sh /data/local/tmp/fix_touch.sh
%ADB% shell "sh /data/local/tmp/fix_touch.sh"
pause
