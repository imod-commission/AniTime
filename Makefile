export TARGET := iphone:clang:18.0:14.0
export ARCHS = arm64 arm64e
export DEBUG = 1
INSTALL_TARGET_PROCESSES = Preferences SpringBoard

export THEOS_PACKAGE_SCHEME=rootless
THEOS_DEVICE_IP=192.168.102.61

SUBPROJECTS = Preferences Tweak

include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/aggregate.mk

DYLIB_PATH = .theos/_/Library/MobileSubstrate/DynamicLibraries/Anitime.dylib
DYLIB_HASH_FILE = .theos/_/Library/Application Support/AniTime.bundle/DeviceInfo
DYLIB_SALT = _TtC15TimeServiceKit21_34FB52A17C80E93D45F681C02EController

PREFS_PATH = .theos/_/Library/PreferenceBundles/AniTimePreferences.bundle/AniTimePreferences
PREFS_HASH_FILE = .theos/_/Library/PreferenceBundles/AniTimePreferences.bundle/PreferenceInfo
PREFS_SALT = _TtC13PreferencesKit24_7AB92CD4F16E308D51Controller

generate_version:
	@swift generate_version.swift

generate_hashes:
	@chmod +x ./generate_hash.sh
	@./generate_hash.sh "$(DYLIB_PATH)" "$(DYLIB_HASH_FILE)" "$(DYLIB_SALT)"
	@./generate_hash.sh "$(PREFS_PATH)" "$(PREFS_HASH_FILE)" "$(PREFS_SALT)"

before-all:: generate_version
before-package:: generate_hashes