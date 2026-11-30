#!/system/bin/sh
dumpsys SurfaceFlinger | grep -A6 "+ DisplayDevice"
dumpsys display | grep -E "DisplayDeviceInfo|mBaseDisplayInfo|mOverrideDisplayInfo|mDisplayInfo|PhysicalDisplayInfo" | head -8
dumpsys window displays | head -20
ls -l /data/system/display_settings.xml 2>&1; cat /data/system/display_settings.xml 2>&1
ls -l /cache /metadata 2>&1
