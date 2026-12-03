# AndroidProducts.mk — product registry for the J313 device target.
#
# No COMMON_LUNCH_CHOICES: the Android 17 lunch-combo release suffix
# moves with QPRs — use `breakfast j313` (or `lunch` with no args and
# pick from the list) so the correct release resolves automatically.

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/aosp_j313.mk \
    $(LOCAL_DIR)/lineage_j313.mk \
    $(LOCAL_DIR)/twrp_j313.mk
