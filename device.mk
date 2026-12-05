# Copyright (C) 2017-2023 The Android Open Source Project
# Copyright (C) 2014-2023 The Team Win LLC
# SPDX-License-Identifier: Apache-2.0

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)

# Enable project quotas and casefolding for emulated storage without sdcardfs
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Enable updating of APEXes
#$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)

# Enable virtual A/B OTA
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota.mk)

# Installs gsi keys into ramdisk, to boot a developer GSI with verified boot.
$(call inherit-product-if-exists, $(SRC_TARGET_DIR)/product/gsi_keys.mk)

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Kernel version selector: 6.18 (default) or 5.4
REDWOOD_KERNEL_VERSION ?= 6.18

# SHIPPING API
PRODUCT_SHIPPING_API_LEVEL := 31

# VNDK API
PRODUCT_TARGET_VNDK_VERSION := 31

# A/B
AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

PRODUCT_PACKAGES += \
    otapreopt_script

# Update engine
PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier

PRODUCT_PACKAGES_DEBUG += \
    update_engine_client

# Boot control HAL (AIDL QTI)
PRODUCT_PACKAGES += \
    android.hardware.boot-service.qti.redwood.recovery

PRODUCT_PACKAGES_DEBUG += \
    bootctl

# Fastbootd
TW_INCLUDE_FASTBOOTD := true

PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.1-impl-mock

# Screen
TARGET_SCREEN_HEIGHT := 2400
TARGET_SCREEN_WIDTH := 1080

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH) \
    hardware/qcom-caf/bootctrl

PRODUCT_PACKAGES += \
    qcom_decrypt \
    qcom_decrypt_fbe

PRODUCT_COPY_FILES += \
    $(OUT_DIR)/target/product/$(PRODUCT_RELEASE_NAME)/obj/SHARED_LIBRARIES/libandroidicu_intermediates/libandroidicu.so:$(TARGET_COPY_OUT_RECOVERY)/root/system/lib64/libcuuc.so

TARGET_RECOVERY_DEVICE_MODULES += \
    libion \
    libxml2 \
    libandroidicu \
    libhardware

RECOVERY_LIBRARY_SOURCE_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libion.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libxml2.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libhardware.so

# Kernel modules (Unified ramdisk: both 6.18 and 5.4, loaded by uname -r)
# Exclude non-recovery 6.18 modules (Wi-Fi, IPA/RMNET, Camera, GPU, Video,
# Audio codecs, Bluetooth, TIPC, ZRAM, WALT/DCVS) to save ~50 MB in ramdisk
# and prevent boot.img repack oversize on recovery_as_boot (e.g. A16 5.4 kernel).
REDWOOD_6_18_EXCLUDED_MODULES := \
    bluetooth.ko \
    bolero_cdc_dlkm.ko \
    bt_fm_slim.ko \
    btbcm.ko \
    btpower.ko \
    btqca.ko \
    bwmon.ko \
    camcc-sc7280.ko \
    camera.ko \
    cfg80211.ko \
    cnss_nl.ko \
    cnss_prealloc.ko \
    cnss_utils.ko \
    gpucc-sc7280.ko \
    gsim.ko \
    hci_uart.ko \
    hdmi_dlkm.ko \
    icnss2.ko \
    ipam.ko \
    ipanetm.ko \
    machine_dlkm.ko \
    mbhc_dlkm.ko \
    memlat.ko \
    msm-vidc.ko \
    msm_kgsl.ko \
    msm_performance.ko \
    native_dlkm.ko \
    pinctrl_lpi_dlkm.ko \
    pinctrl_wcd_dlkm.ko \
    platform_dlkm.ko \
    q6_dlkm.ko \
    qcom-dcvs.ko \
    rmnet_core.ko \
    rmnet_ctl.ko \
    rmnet_mem.ko \
    rx_macro_dlkm.ko \
    sched-walt.ko \
    stub_dlkm.ko \
    swr_ctrl_dlkm.ko \
    swr_dlkm.ko \
    swr_dmic_legacy_dlkm.ko \
    swr_haptics_dlkm.ko \
    tipc.ko \
    tipc_diag.ko \
    tx_macro_dlkm.ko \
    usb_f_ccid.ko \
    usb_f_cdev.ko \
    usb_f_gsi.ko \
    usb_f_qdss.ko \
    va_macro_dlkm.ko \
    videocc-sc7280.ko \
    wcd937x_dlkm.ko \
    wcd937x_slave_dlkm.ko \
    wcd938x_dlkm.ko \
    wcd938x_slave_dlkm.ko \
    wcd9xxx_dlkm.ko \
    wlan.ko \
    wsa883x_dlkm.ko \
    wsa_macro_dlkm.ko \
    zram.ko

KERNEL_6_18_PATH := device/xiaomi/redwood-kernel-6.18
REDWOOD_6_18_MODULES := $(filter-out $(addprefix $(KERNEL_6_18_PATH)/vendor_ramdisk/,$(REDWOOD_6_18_EXCLUDED_MODULES)),$(wildcard $(KERNEL_6_18_PATH)/vendor_ramdisk/*.ko))
ifneq ($(REDWOOD_6_18_MODULES),)
PRODUCT_COPY_FILES += \
    $(foreach ko,$(REDWOOD_6_18_MODULES),$(ko):$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/modules/6.18/$(notdir $(ko))) \
    $(foreach modfile,modules.alias modules.blocklist modules.dep modules.load modules.options modules.softdep,$(KERNEL_6_18_PATH)/vendor_ramdisk/$(modfile):$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/modules/6.18/$(modfile))
endif

PRODUCT_COPY_FILES += \
    $(foreach ko,$(wildcard $(LOCAL_PATH)/prebuilt/modules/*.ko),$(ko):$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/modules/5.4/$(notdir $(ko)))

PRODUCT_PROPERTY_OVERRIDES += \
    ro.product.device=$(PRODUCT_RELEASE_NAME)
