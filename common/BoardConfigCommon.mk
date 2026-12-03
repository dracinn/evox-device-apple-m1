# BoardConfigCommon.mk — shared Apple Silicon (Aurora) board configuration.
#
# Included by device/apple/m1/<board>/BoardConfig.mk. Keep board-specific
# values (partition sizes, kernel image names) in the board file.

# --- Architecture -------------------------------------------------------
TARGET_ARCH := arm64
# T8103 is ARMv8.5-A — use the matching variant for better codegen
# (dotprod, etc. already enabled by the variant flags).
TARGET_ARCH_VARIANT := armv8-5a
TARGET_CPU_VARIANT := generic
TARGET_CPU_ABI := arm64-v8a

# No 32-bit userspace: the Aurora/Apple Silicon stack is aarch64-only and
# there is no 32-bit app use-case for the initial bring-up.
TARGET_SUPPORTS_32_BIT_APPS := false
TARGET_SUPPORTS_64_BIT_APPS := true

# --- Kernel -------------------------------------------------------------
# The kernel is built out-of-tree from kernel/aurora (aurora-silicon/linux +
# Android patch series) and prebuilt images are staged into boot/packaging.
TARGET_NO_KERNEL := false
BOARD_USES_PREBUILT_KERNEL := true
# arm64 kernels are raw uncompressed Image — lineage's kernel.mk task
# requires this even for prebuilt flows.
BOARD_KERNEL_IMAGE_NAME := Image
# BOARD_PREBUILT_KERNEL_IMAGE set per-board in BoardConfig.mk
# BOARD_PREBUILT_DTBIMAGE_DIR set per-board in BoardConfig.mk

# --- Graphics -----------------------------------------------------------
# Aurora Mesa AGX: EGL/GLES + Vulkan through Mesa's Android platform.
TARGET_USES_HWC2 := true
USE_OPENGL_RENDERER := true
# Vulkan ICD is provided by Mesa (agx); see hardware/aurora/graphics/vulkan.

# --- Android framework integration --------------------------------------
TARGET_USES_64_BIT_BINDER := true
BOARD_USES_METADATA_PARTITION := true

# No telephony, no cellular: this is a laptop platform.
TARGET_NO_TELEPHONY := true
TARGET_NO_RADIOIMAGE := true

# --- SELinux ------------------------------------------------------------
# Device policy lives in device/apple/m1/<board>/sepolicy.
# Start permissive during bring-up; enforcing before release.
# BOARD_KERNEL_CMDLINE += androidboot.selinux=permissive   (dev only)

# --- Verified boot ------------------------------------------------------
# Apple boot policy + Aurora boot chain replaces a phone AVB flow.
# dm-verity on read-only partitions only after Stage-2 dynamic partitions.
BOARD_AVB_ENABLE := false

# --- Filesystems --------------------------------------------------------
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_EROFS := true
BOARD_FLASH_BLOCK_SIZE := 4096
