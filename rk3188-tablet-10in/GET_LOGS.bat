@echo off
REM Grabs boot logs from the tablet as soon as adb sees it (works in Android, and in recovery if it has adb).
setlocal
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
for /f "tokens=1-3 delims=:." %%a in ("%time: =0%") do set STAMP=%%a%%b%%c
set OUT=cm10_logs\%STAMP%
mkdir "%OUT%" 2>nul
echo Waiting for the tablet to appear on USB (leave it looping, plugged in)...
%ADB% wait-for-any 2>nul || %ADB% wait-for-device
%ADB% devices -l > "%OUT%\devices.txt"
echo Connected - grabbing logs...
%ADB% shell "cat /proc/last_kmsg" > "%OUT%\last_kmsg.txt" 2>&1
%ADB% shell "export PATH=/sbin:/system/sbin:/system/bin:/system/xbin; cat /proc/last_log" > "%OUT%\last_log.txt" 2>&1
%ADB% shell "export PATH=/sbin:/system/sbin:/system/bin:/system/xbin; su -c 'cat /proc/last_log; cat /proc/last_kmsg'" > "%OUT%\last_log_root.txt" 2>&1
%ADB% shell "export PATH=/sbin:/system/bin:/system/xbin; dmesg" > "%OUT%\dmesg.txt" 2>&1
%ADB% shell "export PATH=/sbin:/system/bin:/system/xbin; getprop" > "%OUT%\props.txt" 2>&1
%ADB% shell "export PATH=/sbin:/system/sbin:/system/bin:/system/xbin; cat /cache/recovery/last_log; ls -l /cache/recovery" > "%OUT%\recovery_log.txt" 2>&1
%ADB% shell "export PATH=/sbin:/system/sbin:/system/bin:/system/xbin; ls -l /cache /cache/recovery /tmp; cat /tmp/recovery.log" > "%OUT%\recovery_tmp.txt" 2>&1
%ADB% shell "export PATH=/sbin:/system/bin:/system/xbin; logcat -d -v time; logcat -b events -d" > "%OUT%\logcat.txt" 2>&1
%ADB% shell "export PATH=/sbin:/system/sbin:/system/bin:/system/xbin; ls /dev/block/platform/*/by-name; mount" > "%OUT%\mounts.txt" 2>&1
%ADB% shell "export PATH=/sbin:/system/sbin:/system/bin:/system/xbin; ps; lsmod; cat /proc/cmdline; ls -l /dev/mali* /dev/ump* /dev/graphics; getenforce" > "%OUT%\ps_lsmod.txt" 2>&1
type "%OUT%\devices.txt"
echo Saved to %OUT%
pause
