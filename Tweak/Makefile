TWEAK_NAME = AniTime

AniTime_FILES = $(shell find Sources/AniTime -name '*.swift') $(shell find Sources/AniTimeC -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
AniTime_SWIFTFLAGS = -ISources/AniTimeC/include
AniTime_CFLAGS = -fobjc-arc -ISources/AniTimeC/include
AniTime_FRAMEWORKS = SpringBoard SpringBoardServices

include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/tweak.mk