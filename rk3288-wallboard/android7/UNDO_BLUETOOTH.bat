@echo off
cd /d "%~dp0"
set ADB="%~dp0..\..\adb.exe"
%ADB% wait-for-device
%ADB% root
timeout /t 3 >nul
%ADB% wait-for-device
%ADB% push tools\bt_undo.sh /data/local/tmp/bt_undo.sh
%ADB% shell sh /data/local/tmp/bt_undo.sh
pause
