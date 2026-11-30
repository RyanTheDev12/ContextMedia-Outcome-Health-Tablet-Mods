#!/system/bin/sh
export PATH=/sbin:/system/sbin:/system/bin:/system/xbin
echo "== $1"
dumpsys window | grep -E 'mRotation=|mCurrentAppOrientation|mUserRotation|mForcedAppOrientation|mLastOrientation|mCurrentFocus|mProposedRotation|mPredictedRotation|mCurrentRotation|mEnabled=|mOrientationSensorEnabled'
dumpsys window | grep -A12 'WindowOrientationListener' | grep -vE '^\s*$'
