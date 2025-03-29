#!/bin/bash
set -e  # Exit on error

echo "Preparing build environment..."

# Save original state of files
backup_dir="./build_backup"
mkdir -p "$backup_dir"

# Clean up Makefile
sed -i '' \
    -e '/THEOS_PACKAGE_SCHEME/d' \
    -e '/THEOS_DEVICE_IP/d' \
    -e '/DEBUG/d' \
    -e '/export DEBUG/d' \
    Makefile
    
# Comment out all log calls in Swift files (excluding Log.swift)
echo "Removing logging for release build..."
find ./Tweak -name "*.swift" -not -name "Log.swift" | while read file; do
    cp "$file" "$backup_dir/$(basename "$file")"
    sed -i '' -E 's/([^\/])(log\(.*\))/\1\/\/\2/' "$file"
done

# Exclude Log.swift from compilation by adding it to excluded files in Makefile
# Check if we need to add a new EXCLUDED_FILES line or modify existing one
if grep -q "EXCLUDED_FILES" Makefile; then
    sed -i '' -E 's/EXCLUDED_FILES =.*/& $(wildcard .*\/Log\.swift)/' Makefile
else
    echo "EXCLUDED_FILES = \$(wildcard **/Log.swift)" >> Makefile
fi

# Clean output directory
rm -rf ./packages

# Define build function
build_package() {
    local scheme=$1
    local scheme_option=""
    
    if [ -n "$scheme" ]; then
        echo "Building $scheme package..."
        scheme_option="THEOS_PACKAGE_SCHEME=$scheme"
    else
        echo "Building rootful package..."
    fi
    
    make clean &>/dev/null
    make package FINALPACKAGE=1 $scheme_option &>/dev/null
}

# Build packages
build_package
build_package "rootless"

echo "Restoring source files..."

# Restore original files
find ./Tweak -name "*.swift" -not -name "Log.swift" | while read file; do
    if [ -f "$backup_dir/$(basename "$file")" ]; then
        mv "$backup_dir/$(basename "$file")" "$file"
    fi
done

# Restore Makefile (remove the EXCLUDED_FILES line we added)
sed -i '' '/EXCLUDED_FILES.*Log\.swift/d' Makefile

# Remove backup directory
rm -rf "$backup_dir"

echo "✅ Finished building release packages with logging disabled"
exit 0