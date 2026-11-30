@echo off
cd /d "%~dp0"
set ADB="%~dp0..\..\adb.exe"
%ADB% wait-for-device
%ADB% root
timeout /t 3 >nul
%ADB% wait-for-device
%ADB% push tools\diag_audio.sh /data/local/tmp/diag_audio.sh
%ADB% shell sh /data/local/tmp/diag_audio.sh > diag_audio.txt 2>&1
echo Saved android7\diag_audio.txt
pause
