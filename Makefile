TARGET := iphone:clang:latest:15.0
ARCHS := arm64
include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = LaraBootstrap27
$(APPLICATION_NAME)_FILES = Sources/UI/main.m Sources/LB27/LB27Installer.m
$(APPLICATION_NAME)_CFLAGS = -fobjc-arc -ISources/LB27
$(APPLICATION_NAME)_FRAMEWORKS = UIKit Foundation
include $(THEOS_MAKE_PATH)/application.mk
