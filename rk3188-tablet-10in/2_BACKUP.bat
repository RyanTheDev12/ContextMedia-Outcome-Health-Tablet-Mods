@echo off
REM ============================================================
REM  ContextMedia 10" tablet - full firmware backup (read-only)
REM  Copies every partition except cache and the 27 GB "user"
REM  storage to .\cm10_backup on this PC. Takes ~5-10 minutes.
REM ============================================================
setlocal
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device

echo Checking root...
%ADB% shell "su -c id" > root_test.txt 2>&1
findstr /c:"uid=0" root_test.txt >nul
if not errorlevel 1 (set SU=su -c) else (
  %ADB% shell "su 0 id" > root_test.txt 2>&1
  findstr /c:"uid=0" root_test.txt >nul
  if not errorlevel 1 (set SU=su 0) else (
    echo.
    echo Root did not work. If the tablet showed a Superuser prompt, tap Allow and run this again.
    type root_test.txt
    pause
    exit /b 1
  )
)
echo Root OK (%SU%)

%ADB% push tools\cm_backup.sh /data/local/tmp/cm_backup.sh
%ADB% shell "chmod 755 /data/local/tmp/cm_backup.sh"
echo.
echo Reading partitions on the tablet (system and userdata take a few minutes)...
%ADB% shell "%SU% sh /data/local/tmp/cm_backup.sh"

echo.
%ADB% get-serialno > "%TEMP%\cm10_sn.txt"
set /p SN=<"%TEMP%\cm10_sn.txt"
if "%SN%"=="" set SN=unknown_%RANDOM%
echo Copying backup of tablet %SN% to this PC...
if not exist backups\%SN% mkdir backups\%SN%
%ADB% pull /sdcard/cm_backup/. backups\%SN%
echo.
if exist backups\%SN%\DONE (echo Finished OK. Backup is in %~dp0backups\%SN%) else (echo BACKUP INCOMPLETE - DONE marker missing. Do not flash; re-run this script.)
pause
