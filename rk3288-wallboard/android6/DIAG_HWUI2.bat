@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\diag_hwui2.sh /data/local/tmp/diag_hwui2.sh
%ADB% shell "sh /data/local/tmp/diag_hwui2.sh" > logs\diag_hwui2.txt 2>&1
%ADB% pull /data/local/tmp/st_com.android.systemui.txt logs\
echo Saved
pause
