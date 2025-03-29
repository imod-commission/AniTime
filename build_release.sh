#!/bin/bash

sed -i '' \
    -e '/THEOS_PACKAGE_SCHEME/d' \
    -e '/THEOS_DEVICE_IP/d' \
    -e '/DEBUG/d' \
    -e '/export DEBUG/d' \
    Makefile

rm -rf ./packages

echo "Building rootful package"
make clean > /dev/null
make clean package FINALPACKAGE=1 > /dev/null

echo "Building rootless package"
make clean > /dev/null
make clean package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless > /dev/null

echo "Finished building packages"
exit 0