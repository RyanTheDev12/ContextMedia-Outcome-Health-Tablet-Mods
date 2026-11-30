# ContextMedia / Outcome Health Rockchip revival

Custom firmware, scripts and notes for giving a second life to the Rockchip-based tablets and wallboards that ContextMedia / Outcome Health installed in doctors' offices. Many of these are now being thrown away. With the right files they make good Home Assistant panels, kiosk displays, movie-poster frames and general Android or Linux devices.

> **Status:** hobby project, tested on a handful of units. Every script backs up first and refuses to run on the wrong device, but you are reflashing hardware. Read the device README before you start.

## Supported devices

| Device | Label | SoC | Stock | What this repo gives you | Folder |
|---|---|---|---|---|---|
| 10" tablet | P-TAB-104-ELC-02, P-TAB-105-ELC-03 | RK3188 | Android 4.4 | Android 5.1.1 (Lollipop), tap-to-wake sleep, storage fix | [`rk3188-tablet-10in`](rk3188-tablet-10in) |
| 32" wallboard | UIT232B-U03 | RK3188 | Android 4.4 | Android 5.1.1, Fully Kiosk / Home Assistant screen control, keep-on, screen-off app | [`rk3188-wallboard-32in`](rk3188-wallboard-32in) |
| Wallboard | P-WAL-106-ELC-02 | RK3288 | Android 4.4.4 | **Android 7.1.2** (recommended), Android 6.0.1, or **Debian 13 Linux** | [`rk3288-wallboard`](rk3288-wallboard) |

Check the SoC first: `adb shell getprop ro.board.platform` returns `rk3188` or `rk3288`. The kits are not interchangeable. Some scripts touch partition numbers that mean different things on different boards, and they check before running.

### RK3288 wallboard: what works

| | Android 7.1.2 | Android 6.0.1 | Debian 13 (Linux 6.18) |
|---|---|---|---|
| Display (1920x1080 dual LVDS) | ✅ | ✅ | ✅ |
| GPU | ✅ Mali-T760 | ✅ (patched old driver) | ✅ Panfrost |
| Touch (Weida USB) | ✅ | ✅ | ✅ |
| Wi-Fi (AP6335) | ✅ | ✅ | ✅ |
| Bluetooth | ✅ with `FIX_BLUETOOTH2.bat` | – | untested |
| Sound (ES8323) | ✅ | – | untested |
| Hardware video decoding | ✅ | ❌ (software only) | – |
| Auto-rotate | ❌ | ✅ | – |
| Ethernet | ❌ | – | untested |

## What's in this repo, and what isn't

**Included:** flashing and maintenance scripts (`.bat` for Windows plus the `.sh` they run on the device), device READMEs, kernel patches, configs and device trees, the Home Assistant and Plex dashboards, and Python tools for Rockchip image formats.

**Not included:**
- **Firmware images.** They are large, and most of their contents belong to other people: ASUS (Tinker Board Android), Rockchip, Ugoos, ARM (Mali drivers), and the car-stereo firmware used as the Lollipop base. The device READMEs say where each part came from, and the kernel sources and patches here let you rebuild the kernels yourself.
- **Your device backups.** They contain unit serial numbers and the original firmware. Make your own with `2_BACKUP.bat` before flashing anything.
- **APKs** such as Fully Kiosk Browser. Get them from the original publisher. `6_POST_SETUP.bat` refuses an APK whose checksum doesn't match the genuine release.

The `MD5SUMS` files show the checksums of the images I built, so you can check your own builds against them.

## Quick start

1. Install the Rockchip USB driver (**DriverAssistant**) and **RKDevTool** (v2.8x) on Windows, plus Android **platform-tools** (adb).
2. Copy the device folder into your `platform-tools` folder. The scripts call `..\adb.exe`, and the RK3288 Android 7 scripts call `..\..\adb.exe`.
3. Run `1_IDENTIFY.bat`, then `2_BACKUP.bat`, and keep the backup somewhere safe.
4. Follow the device README.

## Getting into loader mode (flashing mode)

| From | How |
|---|---|
| Android, with adb working | `adb reboot bootloader` |
| Anything else, including a board that won't boot | Unplug power, **hold the pinhole button**, plug power in, and keep holding for about 10 s |
| Linux build on the RK3288 | See [`rk3288-wallboard/linux`](rk3288-wallboard/linux/README.md): `reboot loader` doesn't work there, so set the flag register, then do an instant reboot |

RKDevTool should then say **Found One LOADER Device**.

**On the RK3288 wallboard, tick "Write by Address" in RKDevTool.** Addresses are relative to the Rockchip parameter block; the bootloader adds 0x2000 sectors itself. See [docs/rockchip-notes.md](docs/rockchip-notes.md).

**Never** use RKDevTool's Advanced Function tab for anything except **Export Image**. EraseLBA, EraseAll and Upgrade Loader can wipe the bootloader.

## Repo layout

```
docs/                     Rockchip internals and lessons learned (start here if you're porting)
dashboards/               Home Assistant tablet dashboard, movie-room dashboard, Plex "Now Showing" poster
tools/                    Python tools: RKFW/RKAF unpack, KRNL wrap/verify, boot.img, sparse→raw, cpio edit, ...
rk3188-tablet-10in/       10" tablet kit (Android 5.1.1)
rk3188-wallboard-32in/    32" wallboard kit (Android 5.1.1)
rk3288-wallboard/
  android7/               Android 7.1.2 (Tinker Board system on a custom 4.4 kernel) - recommended
  android6/               Android 6.0.1 (Tinker Board system on the stock 3.10 kernel)
  linux/                  Debian 13 / Armbian userland on mainline 6.18 with a custom device tree
  board/                  Decoded stock 3.10 device tree (pins, PMIC, panel timings)
```

## Credits and sources

- **Android 7.1.2 and 6.0.1:** ASUS Tinker Board (TinkerOS Android V14.4.0.14 and V13.14.0.95). Kernel from [TinkerBoard-Android/rockchip-android-rk-kernel](https://github.com/TinkerBoard-Android/rockchip-android-rk-kernel) at tag `14.4.0.14`.
- **Android 7 Bluetooth stack:** Ugoos RK3288 Nougat beta 4.0.0b (UT3), built from the same Rockchip Android 7.1.2 SDK.
- **Linux:** [Armbian](https://www.armbian.com/) Tinker Board (Debian 13 Trixie) userland, kernel from [kernel.org](https://kernel.org) 6.18.65.
- **Android 5.1.1 (RK3188):** system from an RK3188 car-stereo firmware (MTCD), WebView from AOSP `android-12.1.0_r8`.

These devices were designed for a single purpose and never meant to be reflashed. Nothing here is affiliated with ContextMedia, Outcome Health, ASUS, Rockchip or Ugoos.
