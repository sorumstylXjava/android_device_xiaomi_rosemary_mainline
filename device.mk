#
# Copyright (C) 2022-2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/rosemary_mainline

# A/B & dynamic partitions
AB_OTA_UPDATER := true
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Shipping API / VINTF
TARGET_FOLLOWS_LATEST_SHIPPING_API_LEVEL := true
TARGET_FOLLOWS_LATEST_VINTF_TARGET_LEVEL := true
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Graphics: Mesa/Panfrost + drm_hwcomposer + minigbm-upstream (generic)
TARGET_GRAPHICS := mesa
TARGET_GRAPHICS_EGL := mesa
TARGET_GRAPHICS_VULKAN := none
TARGET_GRAPHICS_ALLOCATOR_HAL := minigbm-upstream
TARGET_GRAPHICS_COMPOSER_HAL := drm_hwcomposer
TARGET_MINIGBM_PLATFORM := generic

# Audio: mainline ALSA/AIDL HAL with custom UCM2 profile.
# Bluetooth audio is disabled for first-boot bringup.
TARGET_AUDIO_HAL := mainline
TARGET_AUDIO_EFFECT_HAL := legacy
TARGET_AUDIO_POLICY := none
TARGET_AUDIO_MAINLINE_UCM_PROFILES := none
$(call soong_config_set_bool,mainline_audio,disable_bluetooth,true)

# Other mainline HAL choices
# Bluetooth and camera are disabled for first-boot bringup.
TARGET_BLUETOOTH_HAL := none
TARGET_BOOT_HAL := default
TARGET_CAMERA_PROVIDER_HAL := none
TARGET_GATEKEEPER_HAL := software-aidl
TARGET_HEALTH_HAL := default-aidl
TARGET_LIGHT_HAL := lineage
TARGET_LIGHT_HAL_SCAN_FOR_BACKLIGHT_DEVICES := true
TARGET_MEMTRACK_HAL := default-aidl
TARGET_POWER_HAL := default-aidl
TARGET_SENSORS_HAL := mainline
TARGET_SENSORS_HAL_MAINLINE_VIRTUAL_BACKEND := false
TARGET_SECURITY_KEYMINT_HAL := default
TARGET_USB_GADGET_HAL := mainline
TARGET_USB_HAL := lineage-basic
TARGET_USB_INIT_SCRIPT := mainline
TARGET_VIBRATOR_HAL := mainline

# Inherit from mainline/common
$(call inherit-product, device/mainline/common/mainline_common.mk)

# Inherit staged vendor firmware
$(call inherit-product-if-exists, vendor/xiaomi/rosemary_mainline/firmware-vendor.mk)

# AAPT / screen
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xxhdpi
TARGET_SCREEN_WIDTH := 1080
TARGET_SCREEN_HEIGHT := 2400
TARGET_SCREEN_DENSITY := 440

# Dalvik heap
$(call inherit-product, frameworks/native/build/phone-xhdpi-6144-dalvik-heap.mk)

# Init, ueventd, fstab, module load list
# ro.boot.hardware on this MT6785 bootloader is mt6785 (as in LineageOS
# rosemary), so mt6785 names are canonical; rosemary aliases are kept so
# bringup also works if the bootloader advertises the board name instead.
PRODUCT_PACKAGES += \
    fstab.mt6785 \
    fstab.mt6785.ramdisk \
    fstab.rosemary \
    fstab.rosemary.ramdisk \
    init.mt6785.rc \
    init.rosemary.rc \
    init.recovery.mt6785.rc \
    init.recovery.rosemary.rc \
    ueventd.mt6785.rc \
    ueventd.rosemary.rc \
    modules.load.normal

# Pristine mainline kernel userspace shim
PRODUCT_PACKAGES += \
    use_memfd.rc

PRODUCT_SOONG_NAMESPACES += \
    $(DEVICE_PATH) \
    kernel/mainline/configs

# Hardware feature descriptors
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/handheld_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/handheld_core_hardware.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.compass.xml \
    frameworks/native/data/etc/android.hardware.sensor.gyroscope.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.gyroscope.xml \
    frameworks/native/data/etc/android.hardware.sensor.light.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.light.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.telephony.subscription.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.telephony.subscription.xml \
    frameworks/native/data/etc/android.hardware.telephony.ims.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.telephony.ims.xml \
    frameworks/native/data/etc/android.hardware.audio.low_latency.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.audio.low_latency.xml \
    frameworks/native/data/etc/android.hardware.audio.output.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.audio.output.xml \
    frameworks/native/data/etc/android.hardware.bluetooth.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth.xml \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth_le.xml \
    frameworks/native/data/etc/android.hardware.camera.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.xml \
    frameworks/native/data/etc/android.hardware.camera.autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.autofocus.xml \
    frameworks/native/data/etc/android.hardware.camera.front.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.front.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml

# Wi-Fi: MTK gen4m cfg80211 driver + AOSP AIDL Wi-Fi HAL; supplicant/hostapd
# come from the mainline/common wpa_supplicant APEX.
# Disabled for first-boot slim build: android.hardware.wifi-service needs
# frameworks/opt/net/wifi + external/libnl, which are not in the slim manifest.
# PRODUCT_PACKAGES += \
#     android.hardware.wifi-service

# UCM2 profiles for mt6785_mt6359 (card driver name)
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/audio/ucm2/MediaTek/mt6785_mt6359/mt6785_mt6359.conf:$(TARGET_COPY_OUT_VENDOR)/etc/alsa/ucm2/MediaTek/mt6785_mt6359/mt6785_mt6359.conf \
    $(DEVICE_PATH)/configs/audio/ucm2/MediaTek/mt6785_mt6359/HiFi.conf:$(TARGET_COPY_OUT_VENDOR)/etc/alsa/ucm2/MediaTek/mt6785_mt6359/HiFi.conf \
    $(DEVICE_PATH)/configs/audio/ucm2/MediaTek/mt6785_mt6359/VoiceCall.conf:$(TARGET_COPY_OUT_VENDOR)/etc/alsa/ucm2/MediaTek/mt6785_mt6359/VoiceCall.conf \
    $(DEVICE_PATH)/configs/audio/ucm2/MediaTek/mt6785_mt6359/mt6785_mt6359.conf:$(TARGET_COPY_OUT_VENDOR)/etc/alsa/ucm2/conf.d/mt6785_mt6359/mt6785_mt6359.conf
