@echo off
REM Step 6: after Android 5.1.1 has booted to a home screen. Disables car apps, sets screen sleep, installs Fully if present.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
set FAPK=..\Fully-Kiosk-Browser-v1.59.2.apk
if exist "%FAPK%" (
  certutil -hashfile "%FAPK%" SHA256 | findstr /i /b "6141f20c04322d33" >nul && (echo Genuine Fully Kiosk 1.59.2 found - installing... & %ADB% install -r "%FAPK%") || (echo Fully APK is NOT the genuine 1.59.2 from fully-kiosk.com - skipping install.)
)
%ADB% push tools\post_setup.sh /data/local/tmp/post_setup.sh
%ADB% shell "/system/bin/sh /data/local/tmp/post_setup.sh"
%ADB% shell "am start -n de.ozerov.fully/.MainActivity" >nul 2>&1
echo.
echo Done. In Fully, set the Start URL to your dashboard (see README).
pause
