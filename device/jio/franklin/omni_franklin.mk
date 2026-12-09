#
# TWRP product for franklin (Jio JHS D200 v3, Amlogic g12a u212_2g)
#

# 32-bit userspace product (see BoardConfig.mk). Do NOT inherit core_64_bit.mk.
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

$(call inherit-product, device/jio/franklin/device.mk)

$(call inherit-product, vendor/twrp/config/common.mk)

PRODUCT_DEVICE := franklin
PRODUCT_NAME := omni_franklin
PRODUCT_BRAND := Jio
PRODUCT_MODEL := JHS D200 v3
PRODUCT_MANUFACTURER := Jio
PRODUCT_RELEASE_NAME := franklin
