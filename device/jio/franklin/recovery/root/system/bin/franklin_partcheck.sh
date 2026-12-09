#!/system/bin/sh
# franklin_partcheck.sh - full partition read/write capability check
# Runs at TWRP boot, logs to /tmp and /cache for review via ADB.
# Tests: existence, read access (first 512 bytes), size, fs type/magic.

LOG=/tmp/franklin_partcheck.log
exec >"$LOG" 2>&1
echo "=== franklin_partcheck start $(date 2>/dev/null || cat /proc/uptime) ==="
echo "kernel: $(uname -r)"
echo "cmdline: $(cat /proc/cmdline)"
echo ""

pass=0
fail=0
warn=0

check_part() {
    local name="$1"
    local dev="$2"
    local expect_fs="$3"

    printf "%-16s %-30s " "$name" "$dev"

    if [ ! -e "$dev" ]; then
        echo "FAIL: device node missing"
        fail=$((fail + 1))
        return
    fi

    # size
    local blkdev=$(basename "$dev")
    local size_file=""
    if [ -f "/sys/class/block/$blkdev/size" ]; then
        local sectors=$(cat "/sys/class/block/$blkdev/size")
        local bytes=$((sectors * 512))
        local mb=$((bytes / 1048576))
        printf "size=%dMB " "$mb"
    else
        printf "size=? "
    fi

    # read test: first 512 bytes
    if dd if="$dev" of=/dev/null bs=512 count=1 2>/dev/null; then
        printf "READ=OK "
    else
        printf "READ=FAIL "
        echo ""
        fail=$((fail + 1))
        return
    fi

    # magic bytes check
    local magic=$(dd if="$dev" bs=1 count=4 2>/dev/null | od -A n -t x1 | head -1 | tr -d ' ')
    local magic16=$(dd if="$dev" bs=1 skip=1080 count=2 2>/dev/null | od -A n -t x1 | head -1 | tr -d ' ')

    local detected="raw"
    case "$magic" in
        53ef*|*53ef*) detected="ext4(hdr)" ;;
        414d4c5f) detected="AML_dtb" ;;
        41564230) detected="AVB0" ;;
        414e4452) detected="ANDROID!" ;;
        f2f52010) detected="f2fs" ;;
    esac
    # ext4 superblock at offset 1080
    if [ "$detected" = "raw" ] && [ "$magic16" = "53ef" ]; then
        detected="ext4"
    fi

    printf "magic=%s " "$detected"

    # write test on safe partitions only
    case "$name" in
        boot|recovery|cache|data|system|vendor|product|odm)
            # test write by opening O_WRONLY, not actually writing data
            if [ -w "$dev" ]; then
                printf "WRITE=OK"
            else
                printf "WRITE=DENY"
                warn=$((warn + 1))
            fi
            ;;
        *)
            printf "WRITE=skip(protected)"
            ;;
    esac

    echo ""
    pass=$((pass + 1))
}

echo "--- Physical partitions ---"
check_part "bootloader"  /dev/block/bootloader  "raw"
check_part "reserved"    /dev/block/reserved     "raw"
check_part "cache"       /dev/block/cache        "ext4"
check_part "env"         /dev/block/env          "raw"
check_part "logo"        /dev/block/logo         "raw"
check_part "recovery"    /dev/block/recovery     "ANDROID!"
check_part "misc"        /dev/block/misc         "raw"
check_part "dtbo"        /dev/block/dtbo         "raw"
check_part "cri_data"    /dev/block/cri_data     "raw"
check_part "param"       /dev/block/param        "ext4"
check_part "boot"        /dev/block/boot         "ANDROID!"
check_part "rsv"         /dev/block/rsv          "raw"
check_part "metadata"    /dev/block/metadata     "ext4"
check_part "vbmeta"      /dev/block/vbmeta       "AVB0"
check_part "tee"         /dev/block/tee          "raw"
check_part "factory"     /dev/block/factory       "vfat"
check_part "oem"         /dev/block/oem          "ext4"
check_part "odm_ext"     /dev/block/odm_ext      "ext4"
check_part "data"        /dev/block/data         "ext4"
check_part "super"       /dev/block/super        "raw"

echo ""
echo "--- Logical partitions (super) ---"
# Try to map logical partitions
if command -v lptools >/dev/null 2>&1; then
    echo "lptools available"
elif [ -e /dev/block/mapper/system ]; then
    echo "dm-mapper already active"
fi

for lp in system vendor product odm; do
    dev="/dev/block/mapper/${lp}_a"
    [ -e "$dev" ] || dev="/dev/block/mapper/$lp"
    [ -e "$dev" ] || dev=""
    if [ -n "$dev" ]; then
        check_part "$lp" "$dev" "ext4"
    else
        printf "%-16s NOT MAPPED (need dm-linear or mount)\n" "$lp"
        warn=$((warn + 1))
    fi
done

echo ""
echo "--- Block device enumeration ---"
ls -la /dev/block/ 2>&1
echo ""
echo "--- /dev/block/by-name (if present) ---"
ls -la /dev/block/by-name/ 2>&1
echo ""
echo "--- /proc/partitions ---"
cat /proc/partitions
echo ""
echo "--- Mount points ---"
cat /proc/mounts
echo ""
echo "--- dm (device-mapper) ---"
ls -la /dev/block/mapper/ 2>&1
dmsetup ls 2>/dev/null || echo "dmsetup not available"
echo ""
echo "--- Storage: USB + SD ---"
ls -la /dev/block/sd* 2>/dev/null || echo "no USB storage"
ls -la /dev/block/mmcblk1* 2>/dev/null || echo "no SD card"
echo ""
echo "--- SELinux ---"
getenforce 2>/dev/null || echo "getenforce not available"
cat /proc/self/attr/current 2>/dev/null
echo ""
echo "--- ADB / USB ---"
getprop sys.usb.state 2>/dev/null
getprop sys.usb.controller 2>/dev/null
ls -la /sys/class/udc/ 2>&1
echo ""
echo "=== SUMMARY: pass=$pass fail=$fail warn=$warn ==="
echo "=== franklin_partcheck done $(cat /proc/uptime) ==="

# Copy to cache for persistence
mkdir -p /cache
grep -q " /cache " /proc/mounts || mount -t ext4 -o rw,nosuid,nodev /dev/block/cache /cache
mkdir -p /cache/recovery/twrp_diag/partcheck
cp "$LOG" /cache/recovery/twrp_diag/partcheck/partcheck.log
sync
