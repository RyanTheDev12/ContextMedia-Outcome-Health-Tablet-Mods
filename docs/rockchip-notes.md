# Rockchip notes and lessons learned

What I had to work out to get these boards running. Most of it applies to any RK3188 or RK3288 device that still has its original 2014–2016 "legacy" Rockchip bootloader.

## Partition layout and addressing (RK3288 wallboard)

- **Partition table:** there isn't a GPT or MBR. Partitions come from the `mtdparts=` line in the **parameter** block (`PARM` magic), stored at **physical sector 0x2000**, with backup copies after it.
- **The 0x2000 offset:** the addresses in `mtdparts` and in RKDevTool are **relative to that block**. The legacy bootloader and Rockchip's kernels add 0x2000 sectors themselves. For example, `userdata` at `0x39A000` in the parameter file sits at physical sector `0x39C000`. A mainline kernel doesn't know about this offset, so the Linux build uses `blkdevparts=` with the physical byte offset instead.
- **Confirming the addressing:** use RKDevTool's Export Image, which uses the same addressing:
  - exporting sector `0x0` returns the parameter;
  - exporting sector `0x6000` returns `RSCE` (the resource partition).
- **Write by Address:** RKDevTool's "Write by Address" uses the same relative addresses. Tick it when you write partitions that aren't in the board's own parameter, such as the Android 7 `vendor0` and `vendor1`.

Stock RK3288 wallboard layout (relative sectors):

| Partition | Start | Notes |
|---|---|---|
| uboot | 0x2000 | never write |
| misc | 0x4000 | write `misc_clear.img` to cancel pending recovery commands |
| resource | 0x6000 | `RSCE`: kernel DTB plus boot logo, read by the bootloader |
| kernel | 0xE000 | `KRNL`-wrapped zImage |
| boot | 0x16000 | `KRNL`-wrapped ramdisk |
| recovery | 0x26000 | |
| backup | 0x36000 | |
| cache | 0x50000 | |
| kpanic | 0x90000 | |
| system | 0x92000 | 1.5 GB |
| metadata | 0x392000 | 16 MB. **This is mmcblk0p11, not user storage.** |
| userdata | 0x39A000 | |

## Image formats

- **KRNL:** `"KRNL"`, then a 32-bit little-endian size, the payload, and a 32-bit little-endian Rockchip CRC. Used for the kernel and boot partitions. `tools/rkcrc.py wrap|verify`.
- **RSCE:** resource image, holding `rk-kernel.dtb` and `logo.bmp`.
- **RKFW/RKAF:** full update image. `tools/rkunpack.py` extracts it.
- **Android sparse:** `tools/simg2img.py` converts it to a raw image.
- **"ANDROID!" boot images:** the RK3188 bootloader on these units **rejects** them and boot-loops. Use KRNL only.

## Booting a new kernel on the stock bootloader

The most reliable method: append the DTB to the zImage (`CONFIG_ARM_APPENDED_DTB`) and force the command line (`CONFIG_CMDLINE_FORCE`).
- The bootloader still reads the **stock** resource.img for its own setup (power chip, logo), so you never have to give it a device tree it doesn't understand.
- The kernel ignores whatever device tree and command line the bootloader passes.
- For Android, also build the ramdisk into the kernel (`CONFIG_INITRAMFS_SOURCE`), so nothing depends on where the bootloader loads `boot`.

## Running a "trust firmware" kernel on a 2014 bootloader (RK3288)

Newer Rockchip BSP kernels (4.4 and up, as in the Tinker Board Android 7 build) expect ARM Trusted Firmware or OP-TEE ("trust.img"). The old bootloader doesn't load any, so the CPU runs in secure mode and any `smc` call goes nowhere and hangs. Things I had to change:

| Symptom | Cause | Fix |
|---|---|---|
| Hangs before anything is shown | `psci` CPU start-up | No `psci` node; use `enable-method = "rockchip,rk3066-smp"` |
| Hangs before anything is shown | FIQ debugger with `FIQ_DEBUGGER_TRUST_ZONE` makes SMC calls in its probe | Drop the `fiq-debugger` node, disable `CONFIG_FIQ_DEBUGGER`, and use a normal `ttyS2` console |
| Hangs at the first timed sleep (`spawn_ksoftirqd`) | The arch timer never counts: **timer7** isn't started by old loaders | Start timer7 in `rockchip_timer_init()`, as mainline does |
| Freezes when `tee-supplicant` starts | The OP-TEE `armtz` driver makes SMC calls | `CONFIG_TEE_SUPPORT=n` |

Mainline Linux already handles all of this, so the Linux build only needed a device tree.

## Debugging with no screen and no serial port

The early hangs were found without a UART, using the **backlight as a signal lamp**:
- `init/main.c` and the decompressor flash the backlight N times at checkpoint N. The backlight enable is GPIO7_B1, and the PWM pin GPIO7_A0 is forced high.
- I filmed the screen with a phone and measured per-frame brightness with `ffmpeg signalstats`. That gives the exact last checkpoint reached.
- Bisecting with quick single blips before each `early_initcall` found the timer7 bug in two runs.

Once the display worked, `console=tty0` plus a "write logcat to /cache every 15 s" init service did the rest. I read the logs back by exporting the cache partition with RKDevTool.

A cheap 3.3 V USB-to-serial adapter on UART2 would have replaced all of that.

## Android 7 gotchas

- **Modified `framework-res.apk`:** editing it, even one resource value, **breaks its signature**, and system_server crash-loops in `PackageManagerService.grantSignaturePermission`. Android 6 tolerated this; Android 7 does not. Use a resource overlay instead, or leave it alone.
- **Tinker Board Bluetooth:** the Tinker build uses Realtek's Bluetooth stack, which speaks H5 over UART. The AP6335 needs a standard H4 stack plus a Broadcom `libbt-vendor.so`.
- **Wi-Fi:** use Rockchip's `CONFIG_AP6XXX` driver, and turn off `RTL_WIRELESS_SOLUTION`, or the kernel fails to link.

## Building old (4.4) kernels with modern tools

- **GCC 8:** fails in `kernel/fork.c` with `.err encountered`. Drop the `const` from the `__r2` register variable in `__put_user_check`.
- **GNU make 4.3+:** rebuilds everything every time. Use the `$(pound)` fix in `scripts/Kbuild.include`.
- **Python 2 wrapper:** Rockchip's `scripts/gcc-wrapper.py` is Python 2, so build with `CC=arm-linux-gnueabihf-gcc`.
- **Host dtc:** needs `HOSTCFLAGS=-fcommon` with newer host GCC.

## Storage on RK3188 units

- **Partition 11 means different things:** on the RK3188 tablets and wallboards it is the large user-storage partition, but on the RK3288 it is the 16 MB `metadata` partition. The storage scripts check `ro.board.platform` before doing anything.
- **Detecting it:** use the sysfs path (`/devices/platform/emmc/mmc_host/mmc0`) with partition 11 in the vold fstab line. The `by-name` path doesn't work with the donor vold.
