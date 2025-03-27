export TARGET := iphone:clang:18.0:14.0
export ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = Preferences SpringBoard
export DEBUG=1

export THEOS_PACKAGE_SCHEME=rootless
THEOS_DEVICE_IP=192.168.102.61

SUBPROJECTS = Preferences Tweak

include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/aggregate.mk

DIR=.theos/_/Library/MobileSubstrate/DynamicLibraries/Anitime.dylib
HASH_FILE=.theos/_/Library/Application\ Support/AniTime.bundle/DeviceInfo

PREFS_DIR=.theos/_/Library/PreferenceBundles/AniPreferences.bundle/AniPreferences
PREFS_HASH_FILE=.theos/_/Library/PreferenceBundles/AniPreferences.bundle/PreferenceInfo

before-package::
	$(ECHO_NOTHING)rm -rf $(HASH_FILE)$(ECHO_END)
	$(ECHO_NOTHING)SHA256=$$(shasum -a 256 $(DIR) | cut -d ' ' -f 1) && SALT=_TtC16AniWindowP29_BD3FAE1C5A7B689C9F3A6D4F12View && CONCAT=$$SHA256$$SALT && HASH=$$(echo -n $$CONCAT | shasum -a 256 | cut -d ' ' -f 1) && echo $$HASH > $(HASH_FILE)$(ECHO_END)
	$(ECHO_NOTHING)rm -rf $(PREFS_HASH_FILE)$(ECHO_END)
	$(ECHO_NOTHING)SHA256=$$(shasum -a 256 $(PREFS_DIR) | cut -d ' ' -f 1) && SALT=_TtC7SwiftUIP33_BD3FAE1C5A7B689C9F3A6D4F12_UIInheritedView && CONCAT=$$SHA256$$SALT && HASH=$$(echo -n $$CONCAT | shasum -a 256 | cut -d ' ' -f 1) && echo $$HASH > $(PREFS_HASH_FILE)$(ECHO_END)
