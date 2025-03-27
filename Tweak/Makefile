TWEAK_NAME = Anitime

Anitime_FILES = $(shell find Sources/Anitime -name '*.swift') $(shell find Sources/AnitimeC -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
Anitime_SWIFTFLAGS = -ISources/AnitimeC/include
Anitime_CFLAGS = -fobjc-arc -ISources/AnitimeC/include

include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/tweak.mk