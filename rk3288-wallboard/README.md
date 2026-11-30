# RK3288 wallboard (P-WAL-106-ELC-02)

RK3288, 2 GB RAM, about 30 GB eMMC, 1920x1080 dual-channel LVDS panel, Weida USB touchscreen, AP6335 Wi-Fi/Bluetooth, ES8323 audio codec, MXC6225 accelerometer, ACT8846 + SYR827/828 power chips. Stock is Android 4.4.4 on kernel 3.10.

Three firmware options. All of them keep the **stock bootloader**: only kernel, system and data partitions are written, and you can switch between them with RKDevTool.

| Option | Folder | Best for |
|---|---|---|
| **Android 7.1.2** | [`android7`](android7/README.md) | Recommended. Newest apps, hardware video, sound, Bluetooth. |
| Android 6.0.1 | [`android6`](android6/README.md) | Auto-rotate. Older. |
| Debian 13 (Linux 6.18) | [`linux`](linux/README.md) | Desktop or kiosk on a mainline kernel. (Can Be slow! Not Fully TesteD!) |

[`board/stock_3.10_devicetree.dts.txt`](board/stock_3.10_devicetree.dts.txt) is the decoded stock device tree. Every pin in the custom device trees came from it.

## Before anything

1. Run `android6\2_BACKUP.bat` while the board is still on its **stock** Android. It needs root adb, which the stock firmware has. It saves every partition to `backups\<serial>\`.
2. Read [docs/rockchip-notes.md](../docs/rockchip-notes.md), especially the parts on addressing and loader mode.

## Don't

- Run the RK3188 kits' storage scripts (`STORAGE_FIX`, `FORMAT_STORAGE`, `DIAG_P11`) on this board. Partition 11 here is `metadata`, not user storage. If it happens, `android6\FIX_METADATA.bat` restores it from your backup.
- Write anything to `uboot` (0x2000), or use EraseLBA/EraseAll/Upgrade Loader in RKDevTool.
