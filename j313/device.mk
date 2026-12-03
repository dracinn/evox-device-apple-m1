# device.mk — J313-specific packages, properties, and file staging.

# --- Init ---------------------------------------------------------------
# These are plain files, not modules — stage via PRODUCT_COPY_FILES only.
# ueventd.j313.rc → ueventd.m1.rc: ueventd loads
# /vendor/etc/ueventd.${ro.hardware}.rc and ro.hardware=m1.
# fstab.m1 also lands in the boot ramdisk (root + first_stage_ramdisk,
# matching device/google/trout): first-stage init cannot read the vendor
# copy before mounting vendor, so without this no partition mounts.
PRODUCT_COPY_FILES += \
    device/apple/m1/j313/fstab.m1:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.m1 \
    device/apple/m1/j313/fstab.m1:$(TARGET_COPY_OUT_RAMDISK)/fstab.m1 \
    device/apple/m1/j313/fstab.m1:$(TARGET_COPY_OUT_RAMDISK)/first_stage_ramdisk/fstab.m1 \
    device/apple/m1/j313/init/init.j313.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.j313.rc \
    device/apple/m1/j313/init/ueventd.j313.rc:$(TARGET_COPY_OUT_VENDOR)/etc/ueventd.m1.rc

# --- Permissions (J313 feature declarations) -----------------------------
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,device/apple/m1/j313/permissions,$(TARGET_COPY_OUT_VENDOR)/etc/permissions)

# --- Overlays -------------------------------------------------------------
DEVICE_PACKAGE_OVERLAYS += device/apple/m1/j313/overlays

# --- Firmware -------------------------------------------------------------
# Aurora firmware blobs (Wi-Fi/Bluetooth/AGX) stage from vendor/apple/firmware
# once the vendor packaging pipeline exists — guarded until then so the
# missing repo is not fatal (and does not spam find errors in every parse).
ifneq ($(wildcard vendor/apple/firmware),)
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,vendor/apple/firmware,$(TARGET_COPY_OUT_FIRMWARE))
endif

# --- Audio: UCM2 profiles --------------------------------------------------
# alsa-ucm-conf-asahi (pinned in manifest) syncs to
# vendor/apple/audio/alsa-ucm-conf — but 61 of its 85 upstream files have
# SPACES in their names ("MacBook Air J313 High-Power Audio Interface.conf"
# family), which PRODUCT_COPY_FILES word-splitting cannot express at all.
# Bring-up: boot first, audio after. The correct mechanism is per-file
# prebuilt_etc modules (Soong handles quoted paths) for the j313 subset
# only, or a vendor-image tarball — tracked as post-boot audio work.
# PRODUCT_COPY_FILES += \
#     $(call find-copy-subdir-files,*,vendor/apple/audio/alsa-ucm-conf/ucm2,$(TARGET_COPY_OUT_VENDOR)/etc/ucm2)

# --- J313 properties -------------------------------------------------------
PRODUCT_VENDOR_PROPERTIES += \
    ro.product.device=j313 \
    ro.product.model="MacBook Air M1" \
    ro.product.brand=Apple \
    ro.hardware=m1 \
    ro.boot.hardware=m1 \
    ro.build.characteristics=laptop \
    ro.apple.device=j313 \
    ro.apple.soc=t8103
