# device.mk — J313-specific packages, properties, and file staging.

# --- Init ---------------------------------------------------------------
# These are plain files, not modules — stage via PRODUCT_COPY_FILES only.
# ueventd.j313.rc → ueventd.m1.rc: ueventd loads
# /vendor/etc/ueventd.${ro.hardware}.rc and ro.hardware=m1.
PRODUCT_COPY_FILES += \
    device/apple/m1/j313/fstab.m1:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.m1 \
    device/apple/m1/j313/init/init.j313.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.j313.rc \
    device/apple/m1/j313/init/ueventd.j313.rc:$(TARGET_COPY_OUT_VENDOR)/etc/ueventd.m1.rc

# --- Permissions (J313 feature declarations) -----------------------------
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,device/apple/m1/j313/permissions,$(TARGET_COPY_OUT_VENDOR)/etc/permissions)

# --- Overlays -------------------------------------------------------------
DEVICE_PACKAGE_OVERLAYS += device/apple/m1/j313/overlays

# --- Firmware -------------------------------------------------------------
# Aurora firmware blobs (Wi-Fi/Bluetooth/AGX) are staged from
# vendor/apple/firmware — populated by `asahidroid sync` + vendor packaging.
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,vendor/apple/firmware,$(TARGET_COPY_OUT_FIRMWARE))

# --- Audio: UCM2 profiles --------------------------------------------------
# alsa-ucm-conf-asahi (pinned in manifest) syncs to
# vendor/apple/audio/alsa-ucm-conf and ships the j313 macaudio UCM2 tree —
# tas5770l speaker amps + cs42l83 codec + DMIC. Staged to /vendor/etc/ucm2
# for the audio HAL (selinux-labeled via sepolicy/file_contexts).
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,vendor/apple/audio/alsa-ucm-conf/ucm2,$(TARGET_COPY_OUT_VENDOR)/etc/ucm2)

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
