@echo off
REM Restores the RK3288 metadata partition (mmcblk0p11) from this units backup, then reboots.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% root
timeout /t 3 >nul
%ADB% wait-for-device
for /d %%d in (backups\*) do if exist "%%d\metadata.img" set BK=%%d
if not defined BK (echo No backups\<serial>\metadata.img found - run 2_BACKUP.bat first & pause & exit /b 1)
%ADB% push "%BK%\metadata.img" /data/local/tmp/metadata.img
%ADB% push tools\fix_metadata.sh /data/local/tmp/fix_metadata.sh
%ADB% shell "sh /data/local/tmp/fix_metadata.sh"
pause
