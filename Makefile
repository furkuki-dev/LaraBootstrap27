TARGET := iphone:clang:latest:15.0
ARCHS := arm64
include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = Bootstrap27
$(APPLICATION_NAME)_FILES = Sources/UI/main.m Sources/JB27/JB27Installer.m
$(APPLICATION_NAME)_CFLAGS = -fobjc-arc -ISources/JB27
$(APPLICATION_NAME)_FRAMEWORKS = UIKit Foundation
include $(THEOS_MAKE_PATH)/application.mk
