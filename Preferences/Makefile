ARCHS = arm64 arm64e
TARGET := iphone:clang:latest:14.5

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = AniTimePreferences

AniTimePreferences_FRAMEWORKS = SwiftUI
AniTimePreferences_FILES = $(shell find Sources/AniTimePreferences -name '*.swift') $(shell find Sources/AniTimePreferencesC -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
AniTimePreferences_SWIFTFLAGS = -ISources/AniTimePreferencesC/include
AniTimePreferences_INSTALL_PATH = /Library/PreferenceBundles
AniTimePreferences_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk

internal-stage::
	$(ECHO_NOTHING)mkdir -p $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences$(ECHO_END)
	$(ECHO_NOTHING)cp entry.plist $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/$(BUNDLE_NAME).plist$(ECHO_END)