@echo off
REM RK3288 wallboard (P-WAL-106-ELC-02) - full firmware backup (read-only). ~10 minutes, ~4 GB.
setlocal
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
echo Switching adb to root (this firmware is a userdebug build)...
%ADB% root
timeout /t 5 >nul
%ADB% wait-for-device
%ADB% shell id > root_test.txt 2>&1
findstr /c:"uid=0" root_test.txt >nul
if errorlevel 1 (
  echo adb root did not work:
  type root_test.txt
  pause
  exit /b 1
)
echo Root OK
%ADB% push tools\rk3288_backup.sh /data/local/tmp/rk3288_backup.sh
echo Reading partitions on the wallboard (system and userdata take a few minutes)...
%ADB% shell "sh /data/local/tmp/rk3288_backup.sh"
%ADB% get-serialno > "%TEMP%\rk_sn.txt"
set /p SN=<"%TEMP%\rk_sn.txt"
if "%SN%"=="" set SN=unknown_%RANDOM%
echo Copying backup of %SN% to this PC...
if not exist backups\%SN% mkdir backups\%SN%
%ADB% pull /sdcard/rk_backup/. backups\%SN%
if exist backups\%SN%\DONE (echo Finished OK. Backup is in %~dp0backups\%SN%) else (echo BACKUP INCOMPLETE - DONE marker missing. Tell Claude.)
pause
