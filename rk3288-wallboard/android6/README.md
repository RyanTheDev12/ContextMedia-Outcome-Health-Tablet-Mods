# RK3288 wallboard (P-WAL-106-ELC-02) -> Android 6.0.1 kit

Working on one unit (2026-11-24): display, GPU, touch, Wi-Fi, auto-rotate with touch following the rotation.

Unit <serial> (backup in backups\<serial>). RK3288, 2 GB RAM, 1920x1080 LVDS panel shown portrait
(stock used ro.sf.hwrotation=270; this build uses 0, see Rotation below), Weida USB touch, AP6335 Wi-Fi, stock Android 4.4.4 on kernel 3.10.0 (Sep 2016).

## What the test build is
- Stock uboot, kernel, resource (device tree) and recovery: NEVER written.
- boot = Android 6.0.1 ramdisk (ASUS Tinker Board TinkerOS_Android 13.14.0.95) in Rockchip KRNL format, with:
  init patched so SELinux stays off (the stock kernel only loads policy v28; Android 6 policy is v30),
  stock drmboot.ko + module loading, adb root without authorization, one-time wipe of the old 4.4 /data.
- system = Tinker Android 6.0.1 grown to 1.5 GB, with the wallboard's own Mali r4p1 graphics
  (libGLES_mali patched for Android 6: CallStack::update symbol), gralloc, lights, sensors, audio HAL,
  kernel modules, Wi-Fi/BT firmware, touch config. No hwcomposer (GPU composition).
- Fixes for the KitKat Mali r4p1 driver on Android 6 (all in images\system.img):
  * libGLES_mali.so: CallStack::update(int,int,int) -> update(int,int); EGL_ANDROID_native_fence_sync hidden
  * libEGL.so: 302 egl/gl names the Mali lib does not provide are blocked from the driver lookup
    (the old driver's eglGetProcAddress returned Android's own wrappers -> loops / EGL_BAD_DISPLAY)
  * libhwui.so: GL_EXT_debug_marker ignored
  * framework-res.apk: config_supportAutoRotation=true (Tinker build had it off)
- boot: auto-rotate switched on at the first completed boot.
- Live fixes for an already-flashed unit (no RKDevTool): FIX_GL.bat, FIX_HWUI.bat, FIX_EGL.bat, FIX_ROTATION.bat, FIX_TOUCH.bat
- Touch: usr/idc/Vendor_2575_Product_7317.idc marks the Weida USB panel as the built-in, orientation-aware touchscreen

## Addresses (from the wallboard's parameter)
| name | address |
|---|---|
| uboot | 0x00002000 (never written) |
| misc | 0x00004000 |
| resource | 0x00006000 (never written) |
| kernel | 0x0000E000 (never written) |
| boot | 0x00016000 |
| recovery | 0x00026000 |
| system | 0x00092000 |

## Flash
1. Backup done (backups\<serial>\DONE).
2. `adb reboot bootloader`. RKDevTool Download Image tab, loader row unchecked:
   misc 0x00004000 images\misc_clear.img | boot 0x00016000 images\boot_krnl.img | system 0x00092000 images\system.img -> Run.
3. First boot can take 10+ minutes. If it loops or stays black: GET_LOGS.bat.

## Restore to stock
Loader mode, RKDevTool: boot 0x00016000 backups\<serial>\boot.img, system 0x00092000 backups\<serial>\system.img,
misc 0x00004000 images\misc_clear.img. (The Android 6 first boot wipes /data; stock 4.4 sets itself up fresh.)

## WARNING
Do NOT run the storage scripts from kit_10in / kit_32in (STORAGE_FIX, FORMAT_STORAGE, DIAG_P11) on this board:
on the RK3288 mmcblk0p11 is the 16 MB metadata partition, not the 27 GB user storage.
If it happens: FIX_METADATA.bat writes back backups\<serial>\metadata.img.

## Rotation (how it is done in this build)
- ro.sf.hwrotation=0: the Android 6 display manager/SurfaceFlinger applied 270 unreliably (some boots not), so Android
  runs in the panel's native landscape and auto-rotate turns it to portrait.
- sensors.rk30board.so (variant B): accelerometer X/Y swapped and one axis negated (MmaSensor::processEvent) so the
  sensor matches the panel's native orientation.
- libandroid_servers.so: Rockchip's NativeInputManager::setDisplayViewport forced the touch orientation to the
  ro.sf.hwrotation value (and 180 -> 0); patched to use the real viewport orientation.
- usr/idc/Vendor_2575_Product_7317.idc: Weida USB touch = internal, orientation-aware touchscreen.
- Side effects: boot animation draws in landscape; with auto-rotate OFF the screen stays landscape.
- Live fixes for a unit flashed with an older image: ROTATION_FIX_B.bat then FIX_TOUCH2.bat.

## Full storage (images\parameter_m6.txt)
Stock layout: userdata 2 GB + radical_update 64 MB + user ~26 GB (only KitKat used "user").
parameter_m6.txt changes only the CMDLINE line: userdata becomes -@0x0039A000 (to the end of the eMMC).
The boot image's fstab has "resize" on /data, so the next boot grows the existing ext4 to fill it (no data loss).
Flash: RKDevTool rows (loader unchecked): parameter 0x00000000 images\parameter_m6.txt + boot 0x00016000 images\boot_krnl.img.
Undo: parameter 0x00000000 backups\<serial>\parameter_stock.txt (the original text) - /data then shrinks back only after
a wipe, so restore the full stock backup in that case.
