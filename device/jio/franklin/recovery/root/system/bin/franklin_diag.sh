#!/system/bin/sh
# franklin_diag.sh - save TWRP boot evidence to /cache so it survives a
# power-cycle and can be read from Android (/cache/recovery/twrp_diag/).
# Usage: franklin_diag.sh <tag>     (started by init.recovery.amlogic.rc)
tag="$1"
mkdir -p /cache
grep -q " /cache " /proc/mounts || mount -t ext4 -o rw,nosuid,nodev /dev/block/cache /cache
out=/cache/recovery/twrp_diag/$tag
mkdir -p "$out" || exit 1

cp /tmp/recovery.log "$out/recovery.log" 2>/dev/null
cp /tmp/franklin_display.log "$out/franklin_display.log" 2>/dev/null
dmesg > "$out/dmesg.txt" 2>&1
getprop > "$out/getprop.txt" 2>&1
ps -A > "$out/ps.txt" 2>&1
ls -l /dev/graphics /dev/input /dev/block/by-name > "$out/dev.txt" 2>&1
cat /proc/mounts > "$out/mounts.txt" 2>&1

# Display state: mode/scaling that systemcontrol is expected to set up
for f in /sys/class/display/mode /sys/class/display/vinfo \
         /sys/class/graphics/fb0/bits_per_pixel /sys/class/graphics/fb0/virtual_size \
         /sys/class/graphics/fb0/free_scale /sys/class/graphics/fb0/free_scale_axis \
         /sys/class/graphics/fb0/window_axis /sys/class/graphics/fb0/scale_axis \
         /sys/class/graphics/fb0/blank /sys/class/graphics/fb0/osd_status \
         /sys/class/amhdmitx/amhdmitx0/hpd_state /sys/class/amhdmitx/amhdmitx0/disp_cap \
         /sys/class/amhdmitx/amhdmitx0/attr; do
    printf '== %s\n' "$f"
    cat "$f" 2>&1
done > "$out/display.txt"
sync
