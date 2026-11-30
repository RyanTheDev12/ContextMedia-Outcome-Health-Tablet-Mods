@echo off
REM Keeps the original landscape setup, turns auto-rotate off, installs the Wi-Fi-at-boot fix, and reboots.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\install-recovery-wb.sh /data/local/tmp/install-recovery-wb.sh
%ADB% push tools\stageW.sh /data/local/tmp/stageW.sh
%ADB% shell "/system/bin/sh /data/local/tmp/stageW.sh 180"
echo The wallboard is rebooting.
pause
