#!/system/bin/sh
echo "accelerometer_rotation=$(settings get system accelerometer_rotation) user_rotation=$(settings get system user_rotation)"
dumpsys window | grep -E "mRotation=|mUserRotationMode|mCurrentAppOrientation|mProposedRotation|mLastOrientation|mFocusedApp|mOrientationSensorEnabled"
l=$(dumpsys sensorservice | grep "^Gravity sensor | The Android"); l=${l#*last 50 events = < }; echo "accel newest-ish: ${l%%,1*}"
dumpsys input | grep -i -A12 "Weida" | grep -E "Orientation|Associated|DeviceType|surfaceOrientation|Viewport" | head
dumpsys display | grep -E "mCurrentOrientation|orientation" | head -5
