@echo off
REM ============================================================
REM  ContextMedia 32" wallboard - full firmware backup (read-only)
REM  Copies every partition except cache and the 27 GB "user"
REM  storage to .\cm10_backup on this PC. Takes ~5-10 minutes.
REM ============================================================
setlocal
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
set IP=
set /p IP=Wallboard IP for network ADB (blank if USB): 
if not "%IP%"=="" %ADB% connect %IP%:5555
%ADB% wait-for-device

echo Checking root...
%ADB% shell id > root_test.txt 2>&1
findstr /c:"uid=0" root_test.txt >nul
if not errorlevel 1 (set SU=direct) else (
  echo adb is not root on this device - this script expects the wallboards root adb.
  type root_test.txt
  pause
  exit /b 1
)
echo Root OK (%SU%)

%ADB% push tools\cm_backup.sh /data/local/tmp/cm_backup.sh
%ADB% shell "chmod 755 /data/local/tmp/cm_backup.sh"
echo.
echo Reading partitions on the tablet (system and userdata take a few minutes)...
%ADB% shell "rm -rf /sdcard/cm_backup; sh /data/local/tmp/cm_backup.sh"

echo.
%ADB% get-serialno > "%TEMP%\cm10_sn.txt"
set /p SN=<"%TEMP%\cm10_sn.txt"
if "%SN%"=="" set SN=unknown_%RANDOM%
echo Copying backup of tablet %SN% to this PC...
if not exist backups\%SN% mkdir backups\%SN%
%ADB% pull /sdcard/cm_backup/. backups\%SN%
echo.
if exist backups\%SN%\DONE (echo Finished OK. Backup is in %~dp0backups\%SN%) else (echo BACKUP INCOMPLETE - DONE marker missing. Tell Claude.)
pause
