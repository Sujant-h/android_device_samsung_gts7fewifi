#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

TARGET_IS_TABLET := true

# Stock T733XXS9DYF1 does not declare android.hardware.audio.pro
TARGET_EXCLUDES_PRO_AUDIO := true

# Power: own powerhint.json (sm7325-common tablet file + touch boost on
# INTERACTION, docs/log.md 2026-11-12 "Serie scroll_teile"). The first
# PRODUCT_COPY_FILES entry for a destination wins, and inherited entries are
# inserted where inherit-product is called, so this must stay above it.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/power/powerhint.json:$(TARGET_COPY_OUT_VENDOR)/etc/powerhint.json

# The tablet ships its RMNET modules under /vendor/lib/modules.
# Select the tablet init file before the inherited vendor copy.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/init/netmgrd.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/netmgrd.rc

# call the common setup
$(call inherit-product, device/samsung/sm7325-common/common.mk)

# call the proprietary setup
$(call inherit-product, vendor/samsung/gts7fewifi/gts7fewifi-vendor.mk)

# Overlay
PRODUCT_PACKAGES += \
    FrameworksResDevice \
    Launcher3ResDevice \
    SettingsProviderResDevice \
    SystemUIResDevice \
    WifiResDevice

# AAPT
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi

# Dalvik heap: 4 GB RAM, use the AOSP 4 GB value instead of the 6 GB
# profile inherited from sm7325-common (256m). Keep in sync with
# init.gts7fewifi.rc (lcd_density 640 override).
PRODUCT_VENDOR_PROPERTIES += \
    dalvik.vm.heapgrowthlimit=192m

# Rest of the AOSP 4 GB profile (frameworks/native/build/phone-xhdpi-4096-dalvik-heap.mk)
# instead of the 6 GB values (16m / 0.5 / 32m).
PRODUCT_VENDOR_PROPERTIES += \
    dalvik.vm.heapstartsize=8m \
    dalvik.vm.heaptargetutilization=0.6 \
    dalvik.vm.heapmaxfree=16m

# LMKD
# Disable watermark-based LOW_MEM kills (lmkd only uses them for
# lowmem_min_oom_score <= 1000). Kills then rely on PSI, swap and thrashing.
# Measured on 4 GB: cold starts 13.4 -> 0.2 of 24, kills -60 %, PSI full +16 %.
PRODUCT_VENDOR_PROPERTIES += \
    ro.lmk.lowmem_min_oom_score=1001

# Estimate usable swap as min(SwapFree, 2 x easily available memory)
# instead of the default ratio 1 (lmkd.cpp get_free_swap). With zram at
# 75 % the default treats swap as full long before it is and kills cached
# apps (LOW_MEM_AND_SWAP). Measured with zram 75 %, n = 6 vs. Build 6:
# kills -80 %, cold starts 2.3 -> 0 of 24, PSI and p99 not worse.
# Ratio 0 (SwapFree only) removed the only active kill path and cost
# PSI full +10 % and SystemUI p99 +28 %.
PRODUCT_VENDOR_PROPERTIES += \
    ro.lmk.swap_compression_ratio=2

# Updater: one JSON per variant in Sujant-h/gts7fewifi-releases (repo root;
# lineage.updater.uri allows at most 91 chars), written by gts7fe-build
# scripts/updater-json.py. microG builds (WITH_GMS)
# and vanilla builds must not offer each other's packages.
ifeq ($(WITH_GMS),true)
GTS7FEWIFI_UPDATER_VARIANT := microg
else
GTS7FEWIFI_UPDATER_VARIANT := vanilla
endif
PRODUCT_PRODUCT_PROPERTIES += \
    lineage.updater.uri=https://raw.githubusercontent.com/Sujant-h/gts7fewifi-releases/main/{device}-$(GTS7FEWIFI_UPDATER_VARIANT).json

# Init files
# Load WLAN through the shared early-init module loader.
$(call soong_config_set_bool,sm7325_init,skip_late_wlan_modprobe,true)

PRODUCT_PACKAGES += \
    init.gts7fewifi.rc \
    wifi_firmware.rc

# Audio
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml \
    $(LOCAL_PATH)/configs/audio/audio_platform_info_diff.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_platform_info_diff.xml \

# Display
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/display/display_id_4630947232161729154.xml:$(TARGET_COPY_OUT_VENDOR)/etc/displayconfig/display_id_4630947232161729154.xml

# Input configs
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/idc/sec_e-pen.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/sec_e-pen.idc \
    $(LOCAL_PATH)/configs/idc/Vendor_04e8_Product_a035.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/Vendor_04e8_Product_a035.idc \
    $(LOCAL_PATH)/configs/keylayout/Vendor_04e8_Product_a035.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/Vendor_04e8_Product_a035.kl

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)
