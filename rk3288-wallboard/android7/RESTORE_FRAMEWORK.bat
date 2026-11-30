@echo off
cd /d "%~dp0"
set ADB="%~dp0..\..\adb.exe"
echo Restoring original framework-res.apk...
%ADB% wait-for-device
%ADB% root
timeout /t 3 >nul
%ADB% wait-for-device
%ADB% push tools\framework-res.orig.apk /data/local/tmp/framework-res.orig.apk || goto fail
%ADB% push tools\restore_fw.sh /data/local/tmp/restore_fw.sh || goto fail
%ADB% shell sh /data/local/tmp/restore_fw.sh
pause
exit /b 0
:fail
echo STOPPED: copy failed, nothing changed.
pause
