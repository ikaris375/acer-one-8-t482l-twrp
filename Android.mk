LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),T482L)
include $(call all-makefiles-under,$(LOCAL_PATH))
endif
