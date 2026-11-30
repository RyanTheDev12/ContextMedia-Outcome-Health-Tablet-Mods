@echo off
REM Sets the panel rotation to 180 degrees (+ Wi-Fi-at-boot hook) and reboots. 180 = original setting.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\install-recovery-wb.sh /data/local/tmp/install-recovery-wb.sh
%ADB% push tools\stageW.sh /data/local/tmp/stageW.sh
%ADB% shell "/system/bin/sh /data/local/tmp/stageW.sh 180"
echo The wallboard is rebooting.
pause
