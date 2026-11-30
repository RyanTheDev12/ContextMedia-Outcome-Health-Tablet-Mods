@echo off
cd /d "%~dp0"
set ADB="%~dp0..\..\adb.exe"
%ADB% wait-for-device
%ADB% root
timeout /t 3 >nul
%ADB% wait-for-device
%ADB% push tools\diag_bt.sh /data/local/tmp/diag_bt.sh
%ADB% shell sh /data/local/tmp/diag_bt.sh > diag_bt.txt 2>&1
echo Saved android7\diag_bt.txt
pause
