#
# TWRP 3.7.1 (twrp-12.1) BoardConfig for franklin
# Jio JHS D200 v3 - Amlogic S905X2 (g12a), board g12a_u212_2g, Android 11 stock
#
# Every value below was checked against the stock dumps on 2026-11-03.
# Rule: never put a comment on the same line as an assignment - make keeps the
# spaces before "#" as part of the value.
#

DEVICE_PATH := device/jio/franklin

# --- Architecture -------------------------------------------------------------
# 64-bit kernel, 32-bit userspace, exactly like stock: stock vendor/odm and the
# stock recovery ramdisk contain zero 64-bit ELF files and
# ro.vendor.product.cpu.abilist64 is empty. Matches TeamWin's own u212 tree.
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a53
TARGET_CPU_SMP := true
TARGET_USES_64_BIT_BINDER := true

# --- Platform -----------------------------------------------------------------
TARGET_BOARD_PLATFORM := g12a
TARGET_BOOTLOADER_BOARD_NAME := franklin
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# --- Kernel -------------------------------------------------------------------
# Stock recovery kernel, byte-exact (gzip Image, 4.9.269, decompresses to the
# dumped vmlinux.gz.out). The proven kernel keeps this first recovery test to
# one new variable: the TWRP ramdisk. Our rebuilt kernel is tested later.
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel

# --- Boot image layout: a copy of the stock recovery.img header ---------------
# Stock: header v2, page 2048, base 0, kernel 0x1080000, ramdisk 0x1000000,
# second 0xF00000, tags 0x100, dtb 0x1F00000. The DTB is an Amlogic "AML_"
# multi-DTB container (entries g12a_u212_1gcable + g12a_u212_2g) stored in BOTH
# the second slot and the v2 dtb field; U-Boot selects the entry with
# aml_dt=g12a_u212_2g and applies the dtbo overlay at boot itself.
BOARD_BOOT_HEADER_VERSION := 2
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt/dtb
BOARD_INCLUDE_RECOVERY_DTBO := true
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/recovery_dtbo.img

# Stock header cmdline, kept verbatim. U-Boot adds its own bootargs (console,
# display, serialno, mac, androidboot.hardware=amlogic, vbmeta state) but these
# values come only from the header:
#   boot_devices      -> ueventd creates /dev/block/by-name/*
#   dynamic_partitions -> recovery can map the logical partitions inside super
# buildvariant=<variant> is appended by the build itself, so it is not listed.
# otg_device=1: TEST for USB device mode (adb). U-Boot passes otg_device=0,
# which leaves USB0 (dwc2_a@ff400000) host-only - /sys/class/udc is empty even
# on stock. The header cmdline is appended after U-Boot's bootargs. If the
# kernel ignores it, nothing changes.
BOARD_KERNEL_CMDLINE := androidboot.dynamic_partitions=true androidboot.dtbo_idx=0 androidboot.boot_devices=ffe07000.emmc use_uvm=1 otg_device=1

# os_version / os_patch_level are set to the stock values, so the Keymaster TA
# sees exactly what it sees with the stock recovery. These args come after the
# build system's own version args, and mkbootimg uses the last value given.
BOARD_MKBOOTIMG_ARGS := \
    --header_version $(BOARD_BOOT_HEADER_VERSION) \
    --kernel_offset 0x01080000 \
    --ramdisk_offset 0x01000000 \
    --second_offset 0x00f00000 \
    --tags_offset 0x00000100 \
    --dtb_offset 0x01f00000 \
    --second $(DEVICE_PATH)/prebuilt/dtb/franklin_stock_aml.dtb \
    --os_version 11.0.0 \
    --os_patch_level 2024-06

# --- Partitions (sizes in bytes; match live_blockmap.txt) ---------------------
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 25165824
BOARD_CACHEIMAGE_PARTITION_SIZE := 1174405120
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
# Logical partitions are ext4 on stock (superblock magic 0xEF53 in all four
# lpunpacked images). board_config.mk requires each COPY_OUT dir to have a
# matching *IMAGE_FILE_SYSTEM_TYPE.
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_ODM := odm
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4

# Dynamic partitions - values from the stock super LP metadata (v10.0):
# one group "amlogic_dynamic_partitions" holding system/vendor/product/odm,
# super = 1837105152. The group gets super minus 4 MiB for metadata.
BOARD_SUPER_PARTITION_SIZE := 1837105152
BOARD_SUPER_PARTITION_GROUPS := amlogic_dynamic_partitions
BOARD_AMLOGIC_DYNAMIC_PARTITIONS_SIZE := 1832910848
BOARD_AMLOGIC_DYNAMIC_PARTITIONS_PARTITION_LIST := system vendor product odm

# --- Verified boot ------------------------------------------------------------
# The box is unlocked (live cmdline: vbmeta.device_state=unlocked,
# verifiedbootstate=orange), and a Magisk-patched boot already boots.
# Stock recovery is SELF-signed: it is not in vbmeta.img's chain list (the
# only chain is "oem"). It carries its own AVB hash footer + vbmeta
# (SHA256_RSA2048, rollback index 1717200000, hash descriptor "recovery").
# libavb treats a missing footer as INVALID_METADATA, which unlocked mode does
# not excuse; a key mismatch it does excuse (as with the Magisk boot). So we
# give recovery the same structure, signed with the AVB test key and the
# same rollback index.
BOARD_AVB_ENABLE := true
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA2048
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1717200000
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 0

# --- Recovery -----------------------------------------------------------------
BOARD_USES_RECOVERY_AS_BOOT := false
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
# Display - hardware test history:
#   7493f49d RGBX_8888 : garbled layout, invisible text, black blotches
#   9d758ab4 BGRA_8888 : fully black screen
# Kernel log of stock recovery: "fb: init fbdev bpp is:32"; U-Boot hands the
# recovery boot over at outputmode=576cvbs (stock recovery's systemcontrol
# then switches the output to HDMI). minuitwrp only reprograms the fb format
# (FBIOPUT_VSCREENINFO) when RECOVERY_FORCE_RGB_565 is set. Forcing RGB_565
# is the setting TeamWin's official u212 tree uses on this SoC.
TARGET_RECOVERY_FORCE_PIXEL_FORMAT := RGB_565
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_HAS_NO_SELECT_BUTTON := true
BOARD_SUPPRESS_SECURE_ERASE := true

# --- Size: the image must fit 25165824 B ---------------------------------------
# Kernel supports only gzip initramfs (CONFIG_RD_GZIP=y, no RD_LZMA/LZ4), so
# the ramdisk must stay gzip - do NOT set LZMA_RAMDISK_TARGETS. The first
# full build was 26427392 B (1.2 MiB over), so optional parts are dropped:
#   fastbootd    - NOT actually dropped: TW_INCLUDE_FASTBOOTD is not set, but
#                  bootable/recovery/prebuilt/Android.mk (lines 41/52) still
#                  installs fastbootd whenever PRODUCT_USE_DYNAMIC_PARTITIONS=true,
#                  so it is in the ramdisk anyway
#   bash, nano   - mksh/toybox shell stays
#   tzdata       - recovery clock shows UTC
#   exFAT FUSE   - kernel has native exFAT
# Do NOT set TW_EXCLUDE_ENCRYPTED_BACKUPS on twrp-12.1: bootable/recovery
# Android.mk:400 tests it inverted (ifneq ... ,) and then links a libopenaes
# that openaes/Android.mk no longer defines, so the build fails.
TW_EXCLUDE_BASH := true
TW_EXCLUDE_NANO := true
TW_EXCLUDE_TZDATA := true
TW_NO_EXFAT_FUSE := true

# --- Crypto -------------------------------------------------------------------
# Stock /data has no fileencryption/forceencrypt flag (vendor fstab.amlogic),
# so there is nothing to decrypt.
TW_INCLUDE_CRYPTO := false
TW_INCLUDE_CRYPTO_FBE := false

# --- TWRP UI for an HDMI TV box -----------------------------------------------
# No touchscreen. TWRP's GUI is driven by touch or a USB mouse (minuitwrp
# check_mouse); IR remote keys only reach text fields. Use a USB mouse.
TW_THEME := landscape_hdpi
TW_NO_SCREEN_TIMEOUT := true
TW_NO_SCREEN_BLANK := true
TW_MAX_BRIGHTNESS := 255
TW_DEFAULT_BRIGHTNESS := 255
TW_NO_BATT_PERCENT := true
TW_NO_HAPTICS := true
TW_EXTRA_LANGUAGES := false
TW_EXCLUDE_TWRPAPP := true
TW_USE_TOOLBOX := true
TW_NO_LEGACY_PROPS := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TW_CUSTOM_CPU_TEMP_PATH := /sys/class/thermal/thermal_zone0/temp
RECOVERY_SDCARD_ON_DATA := true

# TeamWin's u212 tree disables "reboot bootloader" for this SoC family. Stock
# U-Boot does enter fastboot on reboot_mode=fastboot; re-enable after testing.
TW_NO_REBOOT_BOOTLOADER := true

TW_DEVICE_VERSION := franklin-2-debug

# --- Debug build: verbose logging ---
TWRP_EVENT_LOGGING := true
TARGET_RECOVERY_DEVICE_MODULES += strace
