#!/system/bin/sh
# Backlight sleep v5 (no busybox): backlight off after TIMEOUT s without touch/key/remote input; any input wakes it.
# v5: follows Android's sleep state, so Fully Kiosk / Home Assistant "screen off" and "screen on" work
#     (this firmware leaves the backlight on when Android dozes). Touching a sleeping screen wakes Android.
# v4: launching the "Screen Off" app (com.cmkit.screenoff) turns the backlight off right away.
# Android stays awake (dashboard live, touch works). Settings: /data/local/blsleep.conf  (TIMEOUT=300 ; 0 disables)
BL=/sys/class/backlight/rk28_bl/brightness
CONF=/data/local/blsleep.conf
F=/dev/blsleep.activity
TIMEOUT=300
[ -f $CONF ] && . $CONF
typeset -l lname
NODES=""
while read -r line; do
  case "$line" in
    "N: Name="*) lname="$line" ;;
    "H: Handlers="*)
      case "$lname" in *sensor*|*accel*|*gyro*|*compass*|*light*|*proximity*|*headset*) ;;
        *) for w in ${line#H: Handlers=}; do case "$w" in event*) NODES="$NODES $w" ;; esac; done ;;
      esac ;;
  esac
done < /proc/bus/input/devices
[ -z "$NODES" ] && { log -t blsleep "no input devices found, exiting"; exit 1; }
: > $F
for n in $NODES; do getevent -q /dev/input/$n >> $F 2>/dev/null & done
CMD=/dev/blsleep.cmd; : > $CMD
( while true; do
    logcat -v brief -T 1 -s ActivityManager:I 2>/dev/null | while read -r l; do
      case "$l" in *START*com.cmkit.screenoff*) echo off > $CMD ;; esac
    done; sleep 5
  done ) &
log -t blsleep "started, timeout=${TIMEOUT}s, watching:$NODES"
fsize() { set -- $(ls -l "$1" 2>/dev/null); echo "${4:-0}"; }
last=0; idle=0; off=0; saved=128; tick=0; t2=0; aw=1; dz=0
while true; do
  sleep 1
  if [ -s $CMD ]; then
    : > $CMD
    am force-stop com.cmkit.screenoff >/dev/null 2>&1 &
    sleep 1; last=$(fsize $F); idle=0
    if [ $off -eq 0 ]; then cur=$(cat $BL); [ "$cur" -gt 0 ] 2>/dev/null && saved=$cur; echo 0 > $BL; off=1; fi
    log -t blsleep "screen off (button)"
    continue
  fi
  t2=$((t2+1))
  if [ $t2 -ge 2 ]; then t2=0
    case "$(dumpsys power 2>/dev/null | grep mWakefulness=)" in *Awake*|"") aw=1 ;; *) aw=0 ;; esac
  fi
  sz=$(fsize $F)
  if [ $aw -eq 0 ]; then                       # Android asleep/dozing (e.g. Fully screen off)
    if [ $off -eq 0 ]; then cur=$(cat $BL); [ "$cur" -gt 0 ] 2>/dev/null && saved=$cur; echo 0 > $BL; off=1; log -t blsleep "screen off (android sleep)"; fi
    if [ $dz -eq 1 ] && [ "$sz" != "$last" ]; then input keyevent 224 >/dev/null 2>&1 & fi   # touch -> wake Android
    dz=1; last=$sz; continue
  fi
  if [ $dz -eq 1 ]; then                       # Android woke up (Fully screen on, or touch)
    dz=0; echo $saved > $BL; off=0; idle=0; last=$sz; log -t blsleep "screen on (android wake)"; continue
  fi
  if [ "$sz" != "$last" ]; then
    idle=0
    if [ $off -eq 1 ]; then echo $saved > $BL; off=0; fi
    if [ "$sz" -gt 200000 ]; then : > $F; sz=0; fi
    last=$sz
  else
    idle=$((idle+1))
    if [ $off -eq 0 ] && [ $TIMEOUT -gt 0 ] && [ $idle -ge $TIMEOUT ]; then
      cur=$(cat $BL); [ "$cur" -gt 0 ] 2>/dev/null && saved=$cur
      echo 0 > $BL; off=1
    fi
  fi
  tick=$((tick+1)); if [ $tick -ge 60 ]; then tick=0; [ -f $CONF ] && . $CONF; fi
done
