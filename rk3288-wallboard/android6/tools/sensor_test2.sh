#!/system/bin/sh
settings put system accelerometer_rotation 1
i=0
while [ $i -lt 20 ]; do
  i=$((i+1))
  l=$(dumpsys sensorservice | grep "^Gravity sensor | The Android")
  l=${l#*last 50 events = < }
  r=$(dumpsys window | grep mProposedRotation)
  echo "t=$((i*3))s  first-of-last50: ${l%%,1*}   $r"
  sleep 3
done
