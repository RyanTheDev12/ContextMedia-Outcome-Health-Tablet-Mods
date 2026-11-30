#!/system/bin/sh
settings put system accelerometer_rotation 1
echo "auto-rotate ON"
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30; do
  echo "--- t=$((i*2))s"
  dumpsys window | grep -E "mRotation=|mCurrentAppOrientation|mProposedRotation|Accelerometer|mUserRotation"
  dumpsys sensorservice | grep -i -A1 "accel" | grep -i -E "last|[-0-9]\.[0-9]" | head -3
  sleep 2
done
