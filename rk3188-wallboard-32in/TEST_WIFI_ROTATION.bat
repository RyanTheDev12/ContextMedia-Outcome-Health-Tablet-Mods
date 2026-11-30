@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\wifi_test.sh /data/local/tmp/wifi_test.sh
%ADB% push tools\rot.sh /data/local/tmp/rot.sh
echo === Wi-Fi test (about 30 seconds)...
%ADB% shell "/system/bin/sh /data/local/tmp/wifi_test.sh" > test_log.txt 2>&1
echo === Rotation test. Open the Settings app on the wallboard and leave it LANDSCAPE.
pause
%ADB% shell "/system/bin/sh /data/local/tmp/rot.sh LANDSCAPE" >> test_log.txt 2>&1
echo Now turn the wallboard to PORTRAIT, wait 3 seconds, then press a key here.
pause
%ADB% shell "/system/bin/sh /data/local/tmp/rot.sh PORTRAIT" >> test_log.txt 2>&1
type test_log.txt
pause
