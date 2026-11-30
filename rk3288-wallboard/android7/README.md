# Android 7.1 on the RK3288 wallboard (P-WAL-106-ELC-02)

ASUS Tinker Board Android 7.1.2 (TinkerOS Android V14.4.0.14) runs here on a kernel I rebuilt for this board: Linux 4.4.112 from ASUS's matching source, with the wallboard's own device tree.

The **stock bootloader, parameter, resource and boot partitions are not changed.** The kernel carries its own device tree, command line and boot ramdisk.

Status: **boots to the home screen.**
- **Working:** display (dual LVDS), GPU (Mali-T760), touch, Wi-Fi (AP6335), the rotation sensor and the hardware video decoders.
- **Not working yet:** Ethernet (missing clock definition), and sound is not set up.

## Flash (RKDevTool, Download Image tab)

Tick **Write by Address**. Uncheck every other row, including Loader, and keep this order:

| ✔ | Address | Name | File (`kit_rk3288\android7\images\`) |
|---|---|---|---|
| ✔ | `0x00004000` | misc | `misc_clear.img` |
| ✔ | `0x0000E000` | kernel | `kernel_android7.img` |
| ✔ | `0x00050000` | cache | `wipe_16MB.img` |
| ✔ | `0x00092000` | system | `system_android7.img` (1 GB) |
| ✔ | `0x00392000` | metadata | `wipe_16MB.img` |
| ✔ | `0x0039A000` | vendor0 | `vendor0.img` |
| ✔ | `0x003B3000` | vendor1 | `vendor1.img` |
| ✔ | `0x003CC000` | userdata | `wipe_16MB.img` |

- **Addresses:** RKDevTool's addresses are partition-relative, the same numbers as the parameter file. This was confirmed by exporting sectors `0x0`, `0x2000` and `0x6000`.
- **Write by Address:** it must be ticked. `vendor0` and `vendor1` aren't in the board's parameter file, and `userdata` sits somewhere other than where the parameter file says.
- **Updating only the kernel:** flash just the `0x0000E000` row.
- **First boot:** it formats cache, metadata and data, then optimizes apps. It can sit on the Android logo for **10+ minutes**. If it seems stuck, power-cycle once; the second boot finishes faster.

## Getting into loader mode

- **Android:** `adb reboot bootloader`
- **Anything else, or a board that won't boot:** unplug power, hold the **pinhole button**, plug power in, and keep holding for about 10 seconds. RKDevTool then shows "Found One LOADER Device".
- **Linux build:** see the instructions in `linux\README_LINUX.md` (the register write plus the instant reboot).

## adb

- **USB:** the device shows as `CMKWAL106A7`, with root adb.
- **Network:** adb listens on port 5555, so `adb connect <wallboard IP>:5555` works once it's on Wi-Fi.

## Why the stock Tinker kernel can't just be used

The Tinker's Android kernel expects Rockchip's newer bootloader with "trust" (ARM Trusted Firmware / OP-TEE). The wallboard's 2014 bootloader has none of that, so four things had to change. I found them with backlight-flash checkpoints, since nothing showed on screen at first:

1. **CPU start-up:** the classic Rockchip method replaces PSCI firmware calls.
2. **Timer:** timer7 is started at boot, the same as mainline Linux. Without it the ARM timer never ticks, and the kernel hangs at its first timed wait.
3. **Debug console:** the FIQ debug console is off, because it calls trust firmware as soon as it starts. The console is on UART2 instead.
4. **OP-TEE:** the OP-TEE driver is off, because it calls trust firmware when `tee-supplicant` opens it. Android's key storage falls back to software.

Other changes from the Tinker image:
- **Partitions:** `vendor0`/`vendor1` partitions were added for the Mali GPU driver (RK3288 and RK3288W). `/data` starts at `0x3CC000`, about 26 GB.
- **Wi-Fi:** AP6xxx Wi-Fi driver instead of the Tinker's Realtek one.
- **Rotation:** MXC6225 accelerometer enabled.

Debug kernels from the bring-up are kept in `images\_debug`.

## Going back

- **Android 6:** flash the Android 6 `images\` (boot `0x16000`, system `0x92000`, misc `0x4000`), plus `backups\<serial>\kernel.img` at `0xE000`.
- **Linux:** flash the two rows from `linux\README_LINUX.md`.

## Sources

- **System and vendor images:** `Tinker_Board-AndroidN-V14.4.0.14-20200711.zip` (ASUS).
- **Kernel:** `TinkerBoard-Android/rockchip-android-rk-kernel` at tag `14.4.0.14`. All patches are listed in `source\kernel_patches.txt`, and the config and device tree are in `source\`.
- **Compiler:** Arm GCC 8.3-2019.03.

## Building the images yourself

The repo doesn't include the images. To rebuild them:

1. **System and vendor:** download `Tinker_Board-AndroidN-V14.4.0.14-20200711.zip` from ASUS, unzip it, and cut the partitions out of the SD-card image. Its parameter block is at sector 0x2000, and partition addresses are offset by +0x2000.
   - `system`: the first 1 GiB, which is the size of the ext4 filesystem.
   - `vendor0`/`vendor1`: trim each to its filesystem size.
2. **Ramdisk:** take the ramdisk from the Tinker `boot.img` (`tools/bootimg.py unpack`). Then:
   - replace the `fstab.rk30board.bootmode.emmc*` and `.unknown*` files with `source/fstab.rk3288` or `source/fstab.rk3288w`, and set `ro.secure=0`, `ro.adb.secure=0` and `service.adb.tcp.port=5555` in `default.prop` (`tools/cpioedit.py`);
   - save the result as `ramdisk.cpio`, uncompressed, next to the kernel build.
3. **Kernel:** take the source from `TinkerBoard-Android/rockchip-android-rk-kernel` at tag `14.4.0.14`.
   - Apply `source/0001-cmkit-wallboard-android7-kernel.patch` and use `source/config-4.4.112-cmkit-android7` as `.config`. Set `CONFIG_INITRAMFS_SOURCE` to your `ramdisk.cpio`.
   - Build with Arm GCC 8.3: `make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- CC=arm-linux-gnueabihf-gcc HOSTCFLAGS=-fcommon zImage rk3288-cmkit-wal106-android.dtb`.
   - Then `cat zImage rk3288-cmkit-wal106-android.dtb > zImage-dtb` and `tools/rkcrc.py wrap zImage-dtb kernel_android7.img`.
4. **Wipe image:** `wipe_16MB.img` is 16 MiB of zeros. `misc_clear.img` is an all-zero `misc` partition.
5. **Bluetooth:** `FIX_BLUETOOTH2.bat` expects `tools/bluetooth.default.ugoos.so` and `tools/libbt-vendor.ugoos.so`. Take them from Ugoos's "RK3288 NOUGAT UT3/UT3s/UM3 BETA 4.0.0b" firmware:
   - run `tools/rkunpack.py`, then `tools/simg2img.py` on `system.img`;
   - the stack is `/system/lib/hw/bluetooth.default.so` (not `bluetooth_rtk.default.so`);
   - the vendor library is `/lib/libbt-vendor.so` on `vendor0.img`.

`MD5SUMS` lists my builds for comparison. The kernel will differ unless your toolchain and build timestamp match.
