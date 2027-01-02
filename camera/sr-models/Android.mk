# SPDX-License-Identifier: Apache-2.0
LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),benz)
ifneq ($(wildcard $(LOCAL_PATH)/sr_models.bin),)
include $(CLEAR_VARS)
LOCAL_MODULE := benz_sr_models.bin
LOCAL_MODULE_CLASS := ETC
LOCAL_MODULE_STEM := sr_models.bin
LOCAL_SRC_FILES := sr_models.bin
LOCAL_ODM_MODULE := true
LOCAL_MODULE_PATH := $(PRODUCT_OUT)/$(TARGET_COPY_OUT_ODM)/lib64
include $(BUILD_PREBUILT)
endif

ifneq ($(wildcard $(LOCAL_PATH)/sr_ref_models.bin),)
include $(CLEAR_VARS)
LOCAL_MODULE := benz_sr_ref_models.bin
LOCAL_MODULE_CLASS := ETC
LOCAL_MODULE_STEM := sr_ref_models.bin
LOCAL_SRC_FILES := sr_ref_models.bin
LOCAL_ODM_MODULE := true
LOCAL_MODULE_PATH := $(PRODUCT_OUT)/$(TARGET_COPY_OUT_ODM)/lib64
include $(BUILD_PREBUILT)
endif
endif
