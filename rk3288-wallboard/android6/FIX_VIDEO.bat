@echo off
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% push tools\media_codecs.xml /data/local/tmp/media_codecs.xml
%ADB% push tools\fix_codecs.sh /data/local/tmp/fix_codecs.sh
%ADB% shell "sh /data/local/tmp/fix_codecs.sh"
pause
