@echo off
REM Step 6: run after Android 5.1.1 has booted to a home screen.
REM Installs Fully Kiosk (genuine 1.59.2 only) and the Screen Off app, screen sleep v5, the Wi-Fi-at-boot fix,
REM disables the car apps, fixes rotation to landscape, checks internal storage, then reboots.
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
set FAPK=..\Fully-Kiosk-Browser-v1.59.2.apk
if exist "%FAPK%" (
  certutil -hashfile "%FAPK%" SHA256 | findstr /i /b "6141f20c04322d33" >nul && (echo Genuine Fully Kiosk 1.59.2 found - installing... & %ADB% install -r "%FAPK%") || (echo Fully APK is NOT the genuine 1.59.2 from fully-kiosk.com - skipping install.)
) else (echo Fully APK not found in the platform-tools folder - skipping.)
echo Installing Screen Off app...
%ADB% install -r tools\ScreenOff.apk
%ADB% push tools\blsleep.sh /data/local/tmp/blsleep.sh
%ADB% push tools\install-recovery-wb.sh /data/local/tmp/install-recovery-wb.sh
%ADB% push tools\post_setup.sh /data/local/tmp/post_setup.sh
%ADB% shell "/system/bin/sh /data/local/tmp/post_setup.sh"
echo.
echo Rebooting the wallboard...
%ADB% reboot
echo When it is back up: open Fully, set the Start URL (see README), and drag Screen Off to the home screen.
pause
