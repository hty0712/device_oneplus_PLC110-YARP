# Device package configuration for OnePlus Ace 5 Ultra (PLC110)

LOCAL_PATH := device/oneplus/PLC110

# Dynamic partitions / virtual A/B with XOR compression
PRODUCT_USE_DYNAMIC_PARTITIONS := true
ENABLE_VIRTUAL_AB := true
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/compression_with_xor.mk)

# API levels
BOARD_SHIPPING_API_LEVEL := 36
PRODUCT_SHIPPING_API_LEVEL := 36

# Fastbootd
PRODUCT_PACKAGES += \
    fastbootd \
    android.hardware.fastboot@1.0-impl-mock

# TWRP Wi-Fi. Nothing upstream installs the recovery supplicant any more, so it
# is named here; both modules install with their plain stem, i.e.
# /system/bin/wpa_supplicant and /system/bin/wpa_cli, which is what the GUI
# backend runs and what the "wpa_supplicant" init service starts.
PRODUCT_PACKAGES += \
    wpa_supplicant_recovery \
    wpa_cli_recovery

# A/B OTA helpers
AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

PRODUCT_PACKAGES += \
    otapreopt_script \
    cppreopts.sh \
    update_engine \
    update_verifier \
    update_engine_sideload

PRODUCT_PACKAGES_DEBUG += \
    update_engine_client

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)