# lineage_j313.mk — Evolution X product for MacBook Air M1 (j313).
#
# EvoX keeps LineageOS vendor paths: vendor_evolution syncs to
# vendor/lineage in-tree. common_full_tablet_wifionly: the M1 has no
# modem, no telephony stack.

$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)

DEVICE_CODENAME := j313
DEVICE_PATH := device/apple/m1/j313

# Base device configuration (pure-AOSP product, then EvoX layering).
$(call inherit-product, $(DEVICE_PATH)/aosp_$(DEVICE_CODENAME).mk)

# Device identifier. This must come after all inclusions.
PRODUCT_NAME := lineage_$(DEVICE_CODENAME)
PRODUCT_MODEL := MacBook Air M1 (Evolution X)

# Boot animation resolution — built-in 13.3" panel is 2560x1600 landscape.
TARGET_SCREEN_WIDTH := 2560
TARGET_SCREEN_HEIGHT := 1600

# Desktop windowing / laptop form factor flags are set in device-common;
# no telephony, UDFPS, or mobile-radio flags apply to this hardware.
