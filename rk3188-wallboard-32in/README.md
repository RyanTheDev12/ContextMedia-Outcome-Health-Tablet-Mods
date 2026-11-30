# ContextMedia 32" wallboard (UIT232B-U03) -> Android 5.1.1 kit

Proven on unit GEW3MG9L9N (2026-11-23): Wi-Fi, 27 GB storage, screen sleep, Fully screen on/off, movie poster.

Unit GEW3MG9L9N: RK3188, 1 GB RAM, 1920x1080 LVDS via RK616 (panel rotated 180), Weida USB touch,
RTL8723BU USB Wi-Fi, Ethernet, IR remote, BMA220 accelerometer, kernel 3.0.36+ (Sunchip, 2016).

## Built from the 10" kit, plus
- Wallboard's own kernel modules (Mali r4p0 build 5040762), gralloc, backlight + accelerometer HALs
- Realtek Wi-Fi firmware (rtl8723b_fw); Lollipop's RTL8723BU support uses wpa_supplicant_rtl (rtw_suppl_con)
- IR remote key layouts, ro.sf.hwrotation=180. Auto-rotate is OFF: the accelerometer is mounted 90 deg off, so
  portrait is done by the web page itself (poster.html has an orientation setting)
- Boot image mounts the 27 GB "user" partition as internal storage (vold path fix)
- Post-setup adds: Wi-Fi-at-boot hook (echo 1 > /sys/class/rkwifi/driver), screen sleep v5 (follows Fully/HA screen
  on/off, touch wakes, Screen Off app), Fully Kiosk 1.59.2, car apps disabled

## Partition addresses (DIFFERENT from the 10")
| name | address |
|---|---|
| misc | 0x00002000 |
| boot | 0x0000A000 |
| recovery | 0x00010000 |
| system | **0x00282000** |

## Procedure (about 45 minutes, USB cable)
1. Stock wallboard, USB debugging on. `1_IDENTIFY.bat` -> `info_*\01_getprop.txt` must show UIT232B-U03 and rk3188.
2. `2_BACKUP.bat` -> must end with "Finished OK" (backups\<serial>\ has DONE).
3. `adb reboot bootloader`. RKDevTool, Download Image tab, loader row unchecked:
   misc 0x00002000 images\misc_clear.img | boot 0x0000A000 images\boot_debug_krnl.img | system **0x00282000** images\system.img -> Run.
4. Blank screen = diagnostic boot. Wait 30 s, `4_WIPE_DATA.bat` -> WIPED, goes to loader mode.
5. RKDevTool: only boot 0x0000A000 images\boot_krnl.img -> Run. First boot 5-15 min ("Optimizing apps").
6. Genuine Fully-Kiosk-Browser-v1.59.2.apk in platform-tools, then `6_POST_SETUP.bat` (reboots at the end).
   If it says STORAGE NOT MOUNTED: `FORMAT_STORAGE.bat` (formats only the 27 GB user partition).
7. Fully: Start URL `http://<HA>:8123/local/tabletdash/poster.html`. On the page: tap 5x -> Plex token, orientation.
   Drag "Screen Off" from the app drawer to the home screen if wanted. Wi-Fi: join it in Android Settings.
Fixes for an already-flashed unit: STORAGE_FIX.bat (boot image), UPDATE_SLEEP.bat, INSTALL_SCREEN_OFF.bat, WIFI_FIX_LANDSCAPE.bat.

## Restore to stock
boot 0x0000A000, recovery 0x00010000, system 0x00282000 from backups\<serial>\, misc 0x00002000 images\misc_clear.img.
