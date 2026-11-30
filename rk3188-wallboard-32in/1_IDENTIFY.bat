@echo off
REM ============================================================
REM  ContextMedia 32" wallboard - hardware identification
REM  Read-only: changes nothing on the tablet.
REM  Requires adb (Android platform-tools) and USB debugging on.
REM ============================================================
setlocal
set OUT=%~dp0info_%RANDOM%
if not exist "%OUT%" mkdir "%OUT%"

REM Find adb: PATH first, then common install locations
set ADB="%~dp0..\adb.exe"
where adb >nul 2>&1
if errorlevel 1 (
  if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" set ADB="%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
  if exist "C:\platform-tools\adb.exe" set ADB="C:\platform-tools\adb.exe"
  if exist "%USERPROFILE%\platform-tools\adb.exe" set ADB="%USERPROFILE%\platform-tools\adb.exe"
  if exist "%~dp0platform-tools\adb.exe" set ADB="%~dp0platform-tools\adb.exe"
)

echo Using adb: %ADB%
%ADB% start-server
echo.
echo Unplug the 10-inch tablet first so only the wallboard is connected.
set IP=
set /p IP=Wallboard IP address for network ADB (leave blank if it is plugged in by USB): 
if not "%IP%"=="" %ADB% connect %IP%:5555
echo.
echo Waiting for the tablet... (accept the "Allow USB debugging" prompt on it)
%ADB% wait-for-device
%ADB% devices -l > "%OUT%\00_adb_devices.txt"

echo Collecting system properties...
%ADB% shell getprop > "%OUT%\01_getprop.txt"

echo Collecting CPU / kernel info...
%ADB% shell cat /proc/cpuinfo   > "%OUT%\02_cpuinfo.txt"
%ADB% shell cat /proc/version   > "%OUT%\03_kernel_version.txt"
%ADB% shell cat /proc/cmdline   > "%OUT%\04_cmdline.txt"
%ADB% shell cat /proc/meminfo   > "%OUT%\05_meminfo.txt"

echo Collecting storage / partition layout...
%ADB% shell cat /proc/partitions > "%OUT%\06_partitions.txt"
%ADB% shell cat /proc/mounts     > "%OUT%\07_mounts.txt"
%ADB% shell "ls -l /dev/block/platform/*/by-name/ 2>/dev/null; ls -l /dev/block/by-name/ 2>/dev/null; ls -l /dev/block/rknand* /dev/block/mtd* 2>/dev/null" > "%OUT%\08_block_names.txt"
%ADB% shell "cat /proc/mtd 2>/dev/null" > "%OUT%\09_mtd.txt"

echo Collecting drivers (display, touch, wifi)...
%ADB% shell "for f in /sys/bus/i2c/devices/*/name; do echo $f: $(cat $f); done" > "%OUT%\10_i2c_devices.txt"
%ADB% shell "for f in /sys/class/input/input*/name; do echo $f: $(cat $f); done" > "%OUT%\11_input_devices.txt"
%ADB% shell "lsmod 2>/dev/null; cat /proc/modules 2>/dev/null" > "%OUT%\12_modules.txt"
%ADB% shell "ls -lR /system/lib/modules /vendor/lib/modules /system/vendor/firmware /system/etc/firmware 2>/dev/null" > "%OUT%\13_modules_firmware_files.txt"
%ADB% shell dmesg > "%OUT%\14_dmesg.txt"
%ADB% shell "ls /sys/class/net; cat /sys/class/net/wlan0/device/uevent 2>/dev/null; cat /sys/bus/sdio/devices/*/uevent 2>/dev/null" > "%OUT%\15_wifi.txt"
%ADB% shell "ls -lR /proc/device-tree 2>/dev/null | head -400" > "%OUT%\16_device_tree_listing.txt"

echo Collecting device-tree and resource info...
%ADB% shell "cat /proc/device-tree/compatible 2>/dev/null; echo; cat /proc/device-tree/model 2>/dev/null" > "%OUT%\21_dt_model.txt"
%ADB% shell "ls /sys/firmware/devicetree/base 2>/dev/null; ls -l /dev/block/platform/*/by-name/ 2>/dev/null; cat /proc/cmdline 2>/dev/null" > "%OUT%\22_dt_parts.txt"
echo Collecting display info...
%ADB% shell "wm size 2>/dev/null; wm density 2>/dev/null; dumpsys display | grep -i -E 'mBaseDisplayInfo|PhysicalDisplayInfo|density'" > "%OUT%\17_display.txt"
%ADB% shell "ls /sys/class/graphics; cat /sys/class/graphics/fb0/modes 2>/dev/null; cat /sys/class/graphics/fb0/virtual_size 2>/dev/null" >> "%OUT%\17_display.txt"

echo Collecting installed packages and root status...
%ADB% shell pm list packages -f > "%OUT%\18_packages.txt"
%ADB% shell "id; which su; ls -l /system/xbin/su /system/bin/su 2>/dev/null" > "%OUT%\19_root_check.txt"

echo Pulling kernel config (if exposed)...
%ADB% shell "cat /proc/config.gz > /sdcard/cm_config.gz 2>/dev/null"
%ADB% pull /sdcard/cm_config.gz "%OUT%\20_kernel_config.gz" >nul 2>&1
%ADB% shell "rm /sdcard/cm_config.gz 2>/dev/null"

echo.
echo Done. Results are in:
echo   %OUT%
echo.
pause
