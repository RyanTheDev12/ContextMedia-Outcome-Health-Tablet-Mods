# Linux on the RK3288 wallboard (P-WAL-106-ELC-02) — test build 1

Debian 13 (Armbian "Trixie" minimal userland) on a custom mainline kernel, 6.18.65-cmkit.

## What's in `images/`

| File | Goes to (RKDevTool address) | What it is |
|---|---|---|
| `kernel_linux.img` | **kernel** `0x0000E000` | Mainline 6.18.65 kernel with the wallboard's device tree appended, wrapped in the KRNL format |
| `rootfs_armbian_cmkit.img` | **userdata** `0x0039A000` | Armbian root filesystem (1.4 GB; it grows to fill the eMMC on first boot) |
| `rk3288-cmkit-wal106.dtb` | — (already inside the kernel) | Reference copy only |

Check the files against `MD5SUMS` before flashing.

The uboot, parameter, resource, boot and misc partitions are **not touched**.
- The stock Rockchip bootloader still loads the stock `resource.img`, so the boot logo and power setup behave as before.
- The kernel ignores the bootloader's device tree and command line and uses its own.

## How the pieces fit

- **Display:** dual-channel LVDS, 1920x1080, timings and pins copied from the stock device tree. It uses the mainline `rockchip-lvds` driver and `panel-lvds`. Backlight: PWM0 at 150 µs, enable on GPIO7_B1 (active low). Panel power: GPIO7_A3.
- **Power:** ACT8846 plus SYR827/SYR828, the same as Rockchip's RK3288 EVB-ACT8846 reference board. Voltages match the stock boot log.
- **Root filesystem:** the kernel command line defines one partition, `blkdevparts=mmcblk0:-@1937768448(rootfs)`.
  - That's physical sector 0x39C000: RKDevTool's 0x39A000 plus the bootloader's fixed 0x2000-sector offset, confirmed from the stock partition table.
  - Nothing is written to the eMMC partition table or to sector 0.
- **First boot:** Armbian's own resize service is disabled because it edits partition tables. `cmkit-resize.service` runs `resize2fs` once instead.
- **Wi-Fi (AP6335 / BCM4339):**
  - Uses Armbian's `brcmfmac4339-sdio.bin`, plus this board's own calibration file from the stock Android, installed as `brcmfmac4339-sdio.cmkit,p-wal-106.txt`.
  - The stock Android firmware is kept as `brcmfmac4339-sdio.android-stock.bin` as a fallback.
- **Built in:** touch (Weida USB, hid-multitouch), eMMC, USB and LVDS.
- **Modules:** Wi-Fi, Bluetooth, Panfrost GPU, sound (ES8323) and USB network/storage.

## Flash it

1. Put the wallboard in loader mode the same way as for the Android 6 flashes.
2. In RKDevTool, on the **Download Image** tab, uncheck every row.
3. Set up just these two rows. Leave the Loader row unchecked.
   - Address `0x0000E000`, file `linux\images\kernel_linux.img`
   - Address `0x0039A000`, file `linux\images\rootfs_armbian_cmkit.img`
4. Click **Run**. The root filesystem takes a few minutes.

This erases the Android 6 data partition. Apps and settings on the Android side are lost; the Android system partition stays intact.

## What you should see

1. The usual Rockchip logo from the bootloader.
2. The screen goes dark briefly while the Linux display driver takes over. Then the backlight comes back with Linux boot text, then a login prompt. The text is sideways if the board is mounted portrait. That's expected for now; the kiosk setup rotates the screen.
3. The first boot takes 1–2 minutes longer while the filesystem grows.

**First login:** plug in a USB keyboard. Armbian asks you to set a root password, create a user, and choose a locale and Wi-Fi. If Ethernet is plugged in, you can SSH in instead: `ssh root@<ip>`, password `1234`, and it asks you to change it straight away.

## If something's off, tell me which of these you see

| Symptom | Likely cause | Fix (from me) |
|---|---|---|
| Logo, then black with the **backlight off**, forever | Kernel didn't start or the display/backlight didn't come up | I'll need a serial console log or a different DTB |
| Logo, then **backlight on but black** | LVDS/panel timing | DTB change only |
| Picture with **wrong or garbled colours** | LVDS data mapping | Switch `vesa-24` → `jeida-24` (DTB only) |
| Text that stops at "Waiting for root device" | Root partition offset | Command-line change |
| Boots, but no Wi-Fi | Firmware or calibration naming | File rename on the device |

## Going back to Android 6

Flash `backups\<serial>\kernel.img` to `0x0000E000`. Everything else in the Android 6 setup is still on the board.
- On the next boot, the Android first-boot script sees no `/data/.cmkit_m6` marker and wipes `/data`, like after a fresh flash.
- If Android complains about storage, run `FORMAT_STORAGE`, the RK3288 one in this kit, **not** the kit_32in one.

## Sources

- Kernel: kernel.org `linux-6.18.65.tar.xz` (SHA256 checked against `sha256sums.asc`).
- Config: Armbian `config-6.18.65-current-rockchip` with these changes:
  - LVDS, panel-lvds and command-line partitions turned on;
  - appended DTB and a forced command line;
  - module signing and debug info turned off;
  - modules cut to what this board uses.
- See `source/config-6.18.65-cmkit`.
- Device tree: `source/rk3288-cmkit-wal106.dts`.
- Compiler: Arm GNU Toolchain 13.2.rel1.

## Building it yourself

1. **Kernel:** linux-6.18.65 from kernel.org.
   - Apply `source/0001-cmkit-wallboard-mainline-dts.patch` and use `source/config-6.18.65-cmkit` as `.config`.
   - Build `zImage`, `modules` and `rockchip/rk3288-cmkit-wal106.dtb` with the Arm GNU Toolchain 13.2.
   - Then `cat zImage rk3288-cmkit-wal106.dtb > zImage-dtb` and `tools/rkcrc.py wrap zImage-dtb kernel_linux.img`.
2. **Root filesystem:** take it from the Armbian Tinker Board Trixie minimal image (partition 1). Add:
   - the modules (`/usr/lib/modules/6.18.65-cmkit`);
   - `brcmfmac4339-sdio.cmkit,p-wal-106.txt`, which is `nvram_AP6335.txt` from the stock firmware;
   - `source/cmkit-resize.service`, with Armbian's resize service disabled.
   To keep ownership correct, extract with `debugfs rdump` under `fakeroot`, restore modes, then `mke2fs -d` with the original UUID.
