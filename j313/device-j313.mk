# device-j313.mk — OrangeFox recovery-side device config for J313.
#
# Recovery-only builds do not ship a usable prebuilt kernel image, so the
# default OTA kernel VINTF check cannot extract release/config metadata
# (same reason as the reference trees).
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Base userspace for the recovery ramdisk — without this the product has no
# init/shell/binaries at all (mirrors the reference trees: they inherit these
# via their SOC-common device-common.mk). Deliberately NOT inheriting
# device/apple/m1/common/device-common.mk here: that is the full EvoX Android
# config (graphics HALs, Mesa) which does not belong in a recovery image.
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)

PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH)

# recovery/ holds the TWRP/OrangeFox tree: fstab, ramdisk overlay, board vars
TARGET_RECOVERY_DEVICE_DIRS += $(DEVICE_PATH)/recovery/twrp
