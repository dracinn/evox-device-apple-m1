# twrp_j313.mk — OrangeFox recovery product for J313 (MacBook Air M1).
#
# Built inside the standalone OrangeFox workspace (fox_16.0 minimal
# manifest), NOT the AOSP tree — see tools/build/build-recovery.sh.
# The filename pattern is load-bearing: the OrangeFox build system
# auto-derives CUSTOM_VENDOR ("twrp") → inherits vendor/twrp/config/
# common.mk, and PRODUCT_RELEASE_NAME ("j313") → device path.

PRODUCT_PLATFORM := aurora
COMMON_SOC := aurora

PRODUCT_RELEASE_NAME := $(lastword $(subst /, ,$(lastword $(subst _, ,$(firstword $(subst ., ,$(MAKEFILE_LIST)))))))
CUSTOM_VENDOR := $(lastword $(subst /, ,$(firstword $(subst _, ,$(firstword $(MAKEFILE_LIST))))))

$(call inherit-product, vendor/$(CUSTOM_VENDOR)/config/common.mk)

BOARD_VENDOR := $(or $(word 2,$(subst /, ,$(firstword $(MAKEFILE_LIST)))),$(value 2))

PRODUCT_DEVICE := $(PRODUCT_RELEASE_NAME)
PRODUCT_NAME := $(CUSTOM_VENDOR)_$(PRODUCT_DEVICE)
PRODUCT_BRAND := $(BOARD_VENDOR)
PRODUCT_MODEL := MacBook Air M1
PRODUCT_MANUFACTURER := Apple

DEVICE_PATH := device/$(PRODUCT_BRAND)/$(PRODUCT_DEVICE)
COMMON_PATH := device/$(PRODUCT_BRAND)/$(COMMON_SOC)-common

$(call inherit-product, $(DEVICE_PATH)/device-j313.mk)
