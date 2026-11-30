@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
if not exist logs mkdir logs
%ADB% wait-for-device
%ADB% logcat -d -v time > logs\logcat_full.txt
%ADB% logcat -d -b crash -v time > logs\logcat_crash.txt 2>&1
%ADB% shell "ls -l /data/tombstones; cat /data/tombstones/tombstone_0* 2>/dev/null | head -80" > logs\tombstones.txt 2>&1
%ADB% shell getprop > logs\getprop2.txt
echo Saved
pause
