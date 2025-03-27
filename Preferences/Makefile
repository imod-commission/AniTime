include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = AniPreferences

AniPreferences_FRAMEWORKS = SwiftUI
AniPreferences_FILES = $(shell find Sources/AniPreferences -name '*.swift') $(shell find Sources/AniPreferencesC -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
AniPreferences_SWIFTFLAGS = -ISources/AniPreferencesC/include
AniPreferences_INSTALL_PATH = /Library/PreferenceBundles
AniPreferences_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk

internal-stage::
	$(ECHO_NOTHING)mkdir -p $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences$(ECHO_END)
	$(ECHO_NOTHING)cp entry.plist $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/$(BUNDLE_NAME).plist$(ECHO_END)
