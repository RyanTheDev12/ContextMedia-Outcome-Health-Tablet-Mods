@echo off
REM Collects logs from the RK3288 wallboard into logs\ (works on stock 4.4 and on the Android 6 test build).
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
if not exist logs mkdir logs
%ADB% wait-for-device
%ADB% root >nul 2>&1
timeout /t 3 >nul
%ADB% wait-for-device
%ADB% shell getprop > logs\getprop.txt
%ADB% shell dmesg > logs\dmesg.txt
%ADB% shell "cat /proc/last_kmsg 2>/dev/null; cat /proc/last_log 2>/dev/null" > logs\last_kmsg.txt
%ADB% logcat -d -v time > logs\logcat.txt
%ADB% shell "ps; lsmod; df; ls -l /dev/graphics /dev/mali* /sys/class/rkwifi; dumpsys SurfaceFlinger | head -40" > logs\state.txt
echo Saved to logs\
pause
