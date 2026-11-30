#!/system/bin/sh
getpid() { ps | while read u p rest; do case "$rest" in *" $1") echo $p ;; esac; done; }
for n in com.android.systemui com.android.launcher3; do
  p=$(getpid $n); echo "===== $n pid=$p"
  [ -n "$p" ] && debuggerd -b $p > /data/local/tmp/st_$n.txt 2>&1
  grep -A25 -E '"RenderThread"' /data/local/tmp/st_$n.txt | head -40
done
