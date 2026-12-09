#!/system/bin/sh
# franklin_display.sh - set the HDMI mode TWRP should use.
#
# Evidence (TWRP 38d105af diag): in recovery, systemcontrol_static sets
# 480p60hz although the TV's EDID prefers 1080p60hz ("1080p60hz*" in
# disp_cap). The 1920x1080 fb is then free-scaled into a 720x480 window:
# soft and cropped by TV overscan. This picks the EDID-preferred mode
# (the "*" entry), falls back to 1080p60hz, then 720p60hz, and scales the
# 1920x1080 OSD to fill it. Logs to /tmp/franklin_display.log.
LOG=/tmp/franklin_display.log
HDMI=/sys/class/amhdmitx/amhdmitx0
FB=/sys/class/graphics/fb0
exec >>"$LOG" 2>&1
echo "== franklin_display start $(cat /proc/uptime)"

# let systemcontrol finish its own mode setting first
sleep 3
i=0
while [ "$(cat $HDMI/hpd_state 2>/dev/null)" != "1" ] && [ $i -lt 20 ]; do
    sleep 0.5; i=$((i + 1))
done
echo "hpd_state=$(cat $HDMI/hpd_state 2>/dev/null) after $i waits"

cap=$(cat $HDMI/disp_cap 2>/dev/null)
mode=$(echo "$cap" | grep '\*$' | head -n 1 | tr -d '*')
case "$mode" in
    2160p*|smpte*) mode=1080p60hz ;;
esac
if [ -z "$mode" ]; then
    if echo "$cap" | grep -q '^1080p60hz'; then mode=1080p60hz; else mode=720p60hz; fi
fi
case "$mode" in
    1080*) w=1920; h=1080 ;;
    720*)  w=1280; h=720 ;;
    576*)  w=720;  h=576 ;;
    480*)  w=720;  h=480 ;;
    *)     mode=1080p60hz; w=1920; h=1080 ;;
esac
echo "disp_cap preferred -> $mode (${w}x${h}); current $(cat /sys/class/display/mode)"

if [ "$(cat /sys/class/display/mode)" != "$mode" ]; then
    echo "$mode" > /sys/class/display/mode
fi
echo 0 > $FB/free_scale
echo "0 0 1919 1079" > $FB/free_scale_axis
echo "0 0 $((w - 1)) $((h - 1))" > $FB/window_axis
echo 0x10001 > $FB/free_scale
echo "result: mode=$(cat /sys/class/display/mode) window_axis=$(cat $FB/window_axis) free_scale=$(cat $FB/free_scale)"
