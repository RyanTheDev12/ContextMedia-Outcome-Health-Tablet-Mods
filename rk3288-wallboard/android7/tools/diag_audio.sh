#!/system/bin/sh
echo "== kernel"; cat /proc/version
echo "== cards"; cat /proc/asound/cards
echo "== pcm"; cat /proc/asound/pcm
echo "== /dev/snd"; ls -l /dev/snd
echo "== dmesg audio"; dmesg | grep -iE 'es83|asoc|i2s|sound|snd|codec|simple-card|audio' 
echo "== i2c2"; ls /sys/bus/i2c/devices/; cat /sys/bus/i2c/devices/2-0010/name 2>&1
echo "== tinymix"; (which tinymix && tinymix) 2>&1 | head -80
echo "== props"; getprop | grep -iE 'audio|media|hdmi'
echo "== audio libs"; ls -l /system/lib/hw/ | grep -i audio; ls /vendor/lib/hw 2>/dev/null
echo "== audio policy"; ls -l /system/etc/audio* /vendor/etc/audio* 2>/dev/null
echo "== logcat audio"; logcat -d | grep -iE 'audio_hw|AudioFlinger|alsa|tinyalsa|AudioPolicy|audio_route|route_|pcm_open|cannot open|Failed to' | tail -120
echo "== dumpsys media.audio_flinger (head)"; dumpsys media.audio_flinger | head -60
