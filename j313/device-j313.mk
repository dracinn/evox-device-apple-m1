# device-j313.mk — OrangeFox recovery-side device config for J313.
#
# Recovery-only builds do not ship a usable prebuilt kernel image, so the
# default OTA kernel VINTF check cannot extract release/config metadata
# (same reason as the reference trees).
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH)

# recovery/ holds the TWRP/OrangeFox tree: fstab, ramdisk overlay, board vars
TARGET_RECOVERY_DEVICE_DIRS += $(DEVICE_PATH)/recovery/twrp
