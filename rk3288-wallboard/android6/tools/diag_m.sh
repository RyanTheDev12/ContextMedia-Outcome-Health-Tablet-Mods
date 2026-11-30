#!/system/bin/sh
echo "== id"; id
echo "== ps"; ps | grep -v " S \[" | grep -v "\]$" | head -60
echo "== binder"; ls -l /dev/binder /dev/socket /sys/fs/selinux 2>&1 | head -30
echo "== firstboot marker"; ls -la /data | head; cat /data/.cmkit_m6
echo "== logd"; getprop init.svc.logd; ls -l /system/bin/logd
echo "== servicemanager by hand (5s)"; /system/bin/servicemanager & P=$!; sleep 5; kill $P 2>/dev/null; echo "exit/killed: $?"
echo "== logcat"; logcat -d -v brief 2>&1 | tail -150
echo "== logd by hand"; ( /system/bin/logd & sleep 3; kill $! ) 2>&1 | head
echo "== dmesg tail"; dmesg | tail -40
