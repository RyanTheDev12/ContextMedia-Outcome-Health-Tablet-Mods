#!/system/bin/sh
echo "== ps (non-kernel)"; ps | while read u p pp v r w pc s n; do case "$n" in "["*|k*|"") ;; *) echo "$u $p $pp $w $s $n";; esac; done
echo "== init children / blocked"; ps -t 2>/dev/null | grep -v " S " | head -20
echo "== dmesg"; dmesg | grep -v -E "binder|healthd|USB|usb|pcd|android_work|gadget|ep0|DMA|Interrupt|OTG|Device Mode|soft" | tail -60
echo "== data"; ls -la /data | head -40; df
echo "== props"; getprop | grep -E "svc|vold|decrypt|crypto|post_fs|boot"
