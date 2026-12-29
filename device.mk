#
# Copyright (C) 2026 The TeamWin Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/acer/T482L

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 29

# A/B / Boot HAL (used by recovery)
PRODUCT_PACKAGES += \
    android.hardware.boot@1.0-service \
    android.hardware.boot@1.1-service \
    android.hardware.health@2.0-service \
    android.hardware.health@2.1-service

# Fastbootd
PRODUCT_PACKAGES += \
    fastbootd

# Keymaster / HIDL transport deps for vendor blobs
PRODUCT_PACKAGES += \
    libhidltransport \
    libhwbinder \
    libkeymaster3device \
    libpuresoftkeymasterdevice

# Copy recovery root files (init scripts, fstab, twrp.flags, ueventd.rc, vendor blobs)
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/recovery/root,$(TARGET_COPY_OUT_RECOVERY)/root)
