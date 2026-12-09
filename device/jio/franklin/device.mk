#
# TWRP device config for franklin
#

LOCAL_PATH := device/jio/franklin

# Non-A/B, separate recovery partition, logical partitions in super.
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Same as stock recovery prop.default
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=320
