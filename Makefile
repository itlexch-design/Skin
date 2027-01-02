TARGET := iphone:clang:latest:14.0
ARCHS := arm64 arm64e

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := NarutoComboMacro
NarutoComboMacro_FILES := Tweak.m
NarutoComboMacro_FRAMEWORKS := UIKit QuartzCore
NarutoComboMacro_CFLAGS := -fobjc-arc
NarutoComboMacro_LDFLAGS := -Wl,-undefined,dynamic_lookup

include $(THEOS_MAKE_PATH)/tweak.mk
