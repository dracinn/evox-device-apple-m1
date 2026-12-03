# device-common.mk — packages and settings shared across Aurora devices.

# --- Init ---------------------------------------------------------------
# Plain file, not a module — stage it to the path init.j313.rc imports.
PRODUCT_COPY_FILES += \
    device/apple/m1/common/init/init.m1.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.m1.rc

# --- Graphics stack -----------------------------------------------------
# Standard AOSP DRM graphics stack (no bespoke aurora HALs):
#   - minigbm allocator service + stable-C mapper lib (external/minigbm)
#   - drm_hwcomposer APEX: composer3 IComposer service + its init rc +
#     file_contexts all ship inside the APEX (external/drm_hwcomposer)
# All three self-declare their VINTF fragments — see vintf/manifest.xml.
PRODUCT_PACKAGES += \
    android.hardware.graphics.allocator-service.minigbm \
    mapper.minigbm \
    com.android.hardware.graphics.composer.drm_hwcomposer

# drm_hwcomposer: pin the display to the DCP DRM device (card numbering is
# verified on-device; DCP is the only display controller on t8103).
PRODUCT_VENDOR_PROPERTIES += \
    vendor.hwc.drm.device=/dev/dri/card0

# --- Mesa AGX drivers ----------------------------------------------------
# Prebuilt Soong modules in device/apple/m1/prebuilts/graphics/ (the meson
# cross-build staged by build-aosp.sh) — vendor-blob pattern until
# external/mesa-aurora carries its own Android.bp. Layout follows the EGL
# loader convention: egl/lib<API>_<suffix>.so picked up by name scanning;
# vulkan.<suffix>.so under hw/ picked by the Vulkan loader glob.
# libdrm/libz resolve to AOSP vendor variants — see the bp file comment.
PRODUCT_PACKAGES += \
    libEGL_mesa \
    libGLESv1_CM_mesa \
    libGLESv2_mesa \
    libgallium_dri \
    libgbm_mesa \
    dri_gbm \
    vulkan.aurora

PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.egl=mesa \
    ro.hardware.vulkan=aurora

# --- ANGLE (secondary GLES path: GLES over Vulkan) ----------------------
# System ANGLE libs — the loader resolves lib<API>_angle.so and per-app
# selection is via Settings > Developer options > ANGLE preferences (or
# global settings angle_gl_driver_*). Secondary to Mesa GLES; the Vulkan
# ICD above is ANGLE's rendering backend.
PRODUCT_PACKAGES += \
    libEGL_angle \
    libGLESv1_CM_angle \
    libGLESv2_angle

# --- HAL services ---------------------------------------------------------
# The *-service.aurora HAL implementations do not exist yet — they are
# bring-up work, not written software. Android 17 kati hard-fails on
# non-existent PRODUCT_PACKAGES entries, so these stay commented until
# each HAL is actually implemented (audio/wifi/bt/power/health/thermal/
# usb). init.j313.rc service entries are harmless at build time and are
# left for the same future work.
# PRODUCT_PACKAGES += \
#     android.hardware.audio.service.aurora \
#     android.hardware.audio.effect-service.aurora \
#     android.hardware.wifi-service.aurora \
#     android.hardware.bluetooth-service.aurora \
#     android.hardware.power-service.aurora \
#     android.hardware.health-service.aurora \
#     android.hardware.thermal-service.aurora \
#     android.hardware.usb-service.aurora

# --- Input --------------------------------------------------------------
# "Apple SPI Keyboard"/"Apple SPI Touchpad" via evdev/EventHub.
# Note: LOCAL_PATH is not defined in product .mk files — use literal paths.
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,device/apple/m1/common/keylayout,$(TARGET_COPY_OUT_VENDOR)/usr/keylayout) \
    $(call find-copy-subdir-files,*,device/apple/m1/common/idc,$(TARGET_COPY_OUT_VENDOR)/usr/idc)

# --- Feature declarations -----------------------------------------------
# Laptop profile: declare only what the hardware actually provides.
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.wifi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.hardware.bluetooth.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.vulkan.version-1_3.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.version.xml \
    frameworks/native/data/etc/android.hardware.opengles.aep.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.opengles.aep.xml \
    frameworks/native/data/etc/android.software.freeform_window_management.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.freeform_window_management.xml

# Explicitly absent — a MacBook has none of these:
#   android.hardware.telephony, android.hardware.nfc,
#   android.hardware.sensor.accelerometer, android.hardware.sensor.gyroscope,
#   android.hardware.sensor.proximity, android.hardware.camera,
#   android.hardware.touchscreen, android.hardware.gps

# --- System properties --------------------------------------------------
PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware=m1 \
    ro.opengles.version=196610 \
    ro.sf.lcd_density=220 \
    persist.sys.timezone=UTC

# USB gadget configfs control — same story as the other aurora HALs:
# uncomment when android.hardware.usb.gadget-service.aurora is implemented.
# PRODUCT_PACKAGES += \
#     android.hardware.usb.gadget-service.aurora
