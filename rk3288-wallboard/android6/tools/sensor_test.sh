#!/system/bin/sh
echo "== dumpsys sensorservice"; dumpsys sensorservice | head -60
echo "== input devices"; cat /proc/bus/input/devices
N=""; for d in /sys/class/input/input*; do [ "$(cat $d/name)" = gsensor ] && for e in $d/event*; do N=${e##*/}; done; done
echo "== gsensor node: $N"; ls -l /dev/mma8452_daemon /dev/input/$N
echo "== raw gsensor events for 25 s (tilt the board now)"
getevent -lt /dev/input/$N > /data/local/tmp/gs.txt & P=$!; sleep 25; kill $P
head -40 /data/local/tmp/gs.txt; echo "... total lines: $(cat /data/local/tmp/gs.txt | wc -l)"
echo "== iio (mpu6050)"; ls /sys/bus/iio/devices/ 2>&1; for f in /sys/bus/iio/devices/*/name; do echo "$f: $(cat $f)"; done
echo "== sysfs sensors"; ls /sys/class/sensor_class 2>&1; ls /sys/class/misc | grep -i -E "mma|gs|sensor|accel"
