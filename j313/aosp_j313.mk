# aosp_j313.mk — base product definition for MacBook Air M1 (j313).
#
# Pure-AOSP product: usable directly, and inherited by lineage_j313.mk
# which layers Evolution X on top (upstream device-tree convention).

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)

# Shared Apple M1 platform configuration, then this board's pieces.
$(call inherit-product, device/apple/m1/common/device-common.mk)
$(call inherit-product, device/apple/m1/j313/device.mk)

PRODUCT_NAME := aosp_j313
PRODUCT_DEVICE := j313
PRODUCT_BRAND := Apple
PRODUCT_MODEL := MacBook Air M1
PRODUCT_MANUFACTURER := Apple

# Identify as a laptop: freeform windows, keyboard-first input, no
# telephony/touchscreen assumptions in the framework.
PRODUCT_CHARACTERISTICS := laptop

PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi

# API level the device ships with — drives auto-generation of the
# framework compatibility matrix and VINTF target level.
# Android 17 (android-17.0.0_r1 / lineage-24.0 / EvoX cnb) = API 37.
PRODUCT_SHIPPING_API_LEVEL := 37

# The vintf kernel check cannot compare our kernel: 7.3 is newer than any
# mainline LTS the matrix knows (202604 requires >= 6.18, which we
# satisfy), and non-mainline versions are unrepresentable in its LTS
# lineage matching. goldfish/generic devices use the same escape hatch.
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false
