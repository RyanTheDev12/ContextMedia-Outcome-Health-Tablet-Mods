@echo off
REM Saves the first 64 KB of the 27 GB user partition so we can see what filesystem it has (read-only, changes nothing)
cd /d "%~dp0"
set ADB="%~dp0..\adb.exe"
%ADB% wait-for-device
%ADB% shell "dd if=/dev/block/mmcblk0p11 of=/data/local/tmp/p11.bin bs=65536 count=1; blkid /dev/block/mmcblk0p11; ls /system/bin | grep -i -e mkfs -e mke2fs -e newfs -e make_ext4 -e fsck"> p11_info.txt 2>&1
%ADB% pull /data/local/tmp/p11.bin p11.bin
echo Done
pause
