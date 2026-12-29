#
# Copyright (C) 2026 The TeamWin Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from common AOSP config
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from our custom product configuration
$(call inherit-product, $(LOCAL_PATH)/device.mk)

# Inherit some common TWRP stuff
$(call inherit-product, vendor/twrp/config/common.mk)

PRODUCT_DEVICE := T482L
PRODUCT_NAME := twrp_T482L
PRODUCT_BRAND := Acer
PRODUCT_MODEL := Acer One 8 T4-82L
PRODUCT_MANUFACTURER := acer

PRODUCT_GMS_CLIENTID_BASE := android-acer

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="full_tb8766p1_64_bsp-user 10 QP1A.190711.020 1637807355 release-keys"

BUILD_FINGERPRINT := Acer/Acer_One8-T4-82L/AcerOne8T482L:10/QP1A.190711.020/1637807355:user/release-keys
