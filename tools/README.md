# Tools

Small Python 3 scripts for Rockchip and Android image formats. They don't need any third-party modules, except `lzo.py`, which needs `liblzo2`.

| Script | Use |
|---|---|
| `rkunpack.py <update.img> <outdir>` | Unpack a Rockchip `RKFW`/`RKAF` update image into loader, parameter and partition images. Also unwraps `KRNL` images. |
| `rkcrc.py wrap <payload> <out>` / `verify <img>` | Build or check `KRNL`-wrapped kernel and boot images (Rockchip CRC). |
| `bootimg.py unpack <img> <dir>` / `pack <dir> <img>` | Android v0 `ANDROID!` boot images. |
| `simg2img.py <sparse> <raw>` | Android sparse image to raw ext4. |
| `cpioedit.py <in.cpio> <out.cpio> name=file ...` | Replace files inside a newc cpio ramdisk, keeping owners and modes. |
| `lzo.py <zImage> <Image>` | Decompress an LZO-compressed ARM zImage, for example to pull strings or ikconfig from a vendor kernel. |
| `dtbdump.py` | Decode a DTB to readable text. |
| `axml.py`, `arscid.py`, `arscval.py`, `apkinfo.py` | Read binary Android XML and look up or patch `resources.arsc` values. **Note:** patching a signed system APK breaks its signature on Android 7+. |
| `dexref.py` | Find DEX methods that reference given strings. |
| `dfs.py` | Generate `debugfs` commands for scripted ext4 image edits. |
| `mkscreenoff.py` | Build the tiny "Screen Off" launcher APK used on the wallboards. |

**Tip:** `debugfs` from e2fsprogs 1.46 can corrupt an ext4 image when it creates many directories (`mkdir` plus `write`). For big changes, extract with `debugfs rdump` under `fakeroot`, then rebuild with `mke2fs -d`.
