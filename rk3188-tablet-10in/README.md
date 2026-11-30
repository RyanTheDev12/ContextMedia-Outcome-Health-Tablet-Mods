# ContextMedia / Outcome Health 10" tablet (P-TAB-104-ELC-02 and P-TAB-105-ELC-03) -> Android 5.1.1 kit

Proven on one unit (2026-11-22). RK3188, 1 GB RAM, 1920x1080, Ilitek touch, AP6335 Wi-Fi, kernel 3.0.36+.

## What the build contains
- Stock ContextMedia kernel (untouched kernel partition) + Lollipop 5.1.1 ramdisk in Rockchip **KRNL** format
- 5.1.1 system from RK3188 car-stereo firmware (new4_rk3188_5.1 20170307), car apps + stale Google apps removed
- Tablet's own Mali r4p0 graphics stack, gralloc, backlight HAL, kernel modules, Wi-Fi stub `wlan.ko`, Wi-Fi/BT firmware
- No hardware composer (GPU composition) - the KitKat hwcomposer crashes on Lollipop
- WebView 95.0.4638.74 (`com.android.webview`, last version for Lollipop, from AOSP android-12.1.0_r8)
- Tap-to-wake backlight sleep (`/system/bin/blsleep.sh`, started at boot via install-recovery.sh)
- adb is open as root with no authorization prompt (convenient for maintenance; anyone with USB access has root)

## Do NOT
- Use an Android-format ("ANDROID!") boot image: the bootloader rejects it -> boot loop. Only use the *_krnl.img files.
- Rely on the stock recovery: it kernel-panics on these units, so recovery wipes never run. Use step 4 instead.
- Click anything on RKDevTool's Advanced Function tab except Export Image (EraseLBA/EraseAll/Upgrade Loader are destructive).

## You need
- This kit inside the platform-tools folder (scripts use ..\adb.exe)
- RKDevTool v2.86 + DriverAssistant (Radxa: docs.radxa.com -> RKDevTool page). Clear the RK356x sample rows in RKDevTool.
- Fully-Kiosk-Browser-v1.59.2.apk in the platform-tools folder (optional, step 6 installs it)

## Partition addresses (from the tablet's parameter block)
| name | address | size |
|---|---|---|
| misc | 0x00002000 | 4 MB |
| kernel | 0x00004000 | 12 MB (never written) |
| boot | 0x0000A000 | 12 MB |
| recovery | 0x00010000 | 32 MB |
| system | 0x003A2000 | 768 MB |

## Procedure for a new tablet (about 45 minutes)
1. **Stock tablet, USB debugging on** (Settings > About > tap Build number 7x > Developer options). Run `1_IDENTIFY.bat`.
   Check `info_*\01_getprop.txt` says `rk3188` and model `P-TAB-104-ELC-02` or `P-TAB-105-ELC-03`. If not, stop - different hardware.
   (P-TAB-105-ELC-03 = newer Outcome Health model: same board and drivers, 2 GB RAM, its own kernel build. The kit never
   writes the kernel partition, so each tablet keeps its matching kernel and the same images work on both.)
2. **Backup:** `2_BACKUP.bat` (tap Allow on any Superuser prompt). Saves to `backups\<serial>\` (~1.9 GB). Keep it.
3. **Flash:** `adb reboot bootloader` (or power off, hold Volume Up, plug USB). In RKDevTool (Download Image tab), loader row unchecked:
   | check | address | name | path |
   |---|---|---|---|
   | x | 0x00002000 | misc | images\misc_clear.img |
   | x | 0x0000A000 | boot | images\boot_debug_krnl.img |
   | x | 0x003A2000 | system | images\system.img |
   Run, wait for "Download image OK".
4. **Wipe old data:** the tablet boots the diagnostic build (plain white/black screen, that's expected). Wait 30 s, run `4_WIPE_DATA.bat`.
   It prints WIPED and reboots into loader mode.
5. **Final boot image:** in RKDevTool check only `0x0000A000 boot images\boot_krnl.img`, Run.
   First boot: boot animation then "Optimizing apps" - 5-15 minutes.
6. **Post-setup:** `6_POST_SETUP.bat` (disables car apps, sets screen sleep, installs Fully). In Fully set the Start URL:
   `http://<HA>:8123/local/tabletdash/index.html` (or movie.html). Enter the HA token once on the tablet.

## Restore a tablet to stock
Loader mode, RKDevTool rows (all from `backups\<serial>\` except misc):
boot 0x0000A000 `boot.img`, recovery 0x00010000 `recovery.img`, system 0x003A2000 `system.img`, misc 0x00002000 `images\misc_clear.img`.

## Troubleshooting
- Anything odd: run `GET_LOGS.bat` while it's in that state; `last_log.txt` holds the previous boot's kernel log.
- Boot loop right after flashing: wrong boot image format, or misc still holds a recovery command -> re-flash misc_clear + boot_krnl.
- Screen sleep: `adb shell "echo TIMEOUT=600 > /data/local/blsleep.conf"` (seconds, 0 = off). Match `sleepSeconds` in the dashboard.

## Dashboards (one-time, on Home Assistant)
Copy `dashboards\index.html` and `dashboards\movie.html` to HA `config/www/tabletdash/`. See dashboards\README.txt.
