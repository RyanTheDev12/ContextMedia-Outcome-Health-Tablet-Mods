#!/system/bin/sh
ls -l /system/usr/idc/
dumpsys input > /data/local/tmp/inp.txt
grep -n -i -A60 "Weida" /data/local/tmp/inp.txt | grep -i -E "Weida|Classes|Path|Descriptor|ConfigurationFile|DeviceType|AssociatedDisplay|OrientationAware|Viewport|SurfaceOrientation|SurfaceWidth|SurfaceHeight|Raw|XScale|YScale|internal|External|Orientation" | head -60
grep -i "Viewport" /data/local/tmp/inp.txt | head -5
dumpsys window | grep -E "mRotation=|mProposedRotation"
