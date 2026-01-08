#!/bin/bash

# Script to create .app bundle from Swift Package Manager build

set -e

APP_NAME="BTAwake"
BUILD_DIR="build"
APP_BUNDLE="${BUILD_DIR}/${APP_NAME}.app"
CONTENTS_DIR="${APP_BUNDLE}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Creating ${APP_NAME}.app bundle...${NC}"

# Build with Swift Package Manager
echo "Building with Swift Package Manager..."
swift build -c release

# Find the built executable
EXECUTABLE_PATH=$(swift build -c release --show-bin-path)/${APP_NAME}

if [ ! -f "${EXECUTABLE_PATH}" ]; then
    echo -e "${YELLOW}Error: Executable not found at ${EXECUTABLE_PATH}${NC}"
    exit 1
fi

# Create app bundle structure
echo "Creating app bundle structure..."
rm -rf "${APP_BUNDLE}"
mkdir -p "${MACOS_DIR}"
mkdir -p "${RESOURCES_DIR}"

# Copy executable
echo "Copying executable..."
cp "${EXECUTABLE_PATH}" "${MACOS_DIR}/${APP_NAME}"

# Copy resources
echo "Copying resources..."
RESOURCE_FOUND=false
if [ -f "Sources/BTAwake/1-second-of-silence.mp3" ]; then
    cp "Sources/BTAwake/1-second-of-silence.mp3" "${RESOURCES_DIR}/"
    RESOURCE_FOUND=true
elif [ -f "Resources/1-second-of-silence.mp3" ]; then
    cp "Resources/1-second-of-silence.mp3" "${RESOURCES_DIR}/"
    RESOURCE_FOUND=true
fi

if [ "$RESOURCE_FOUND" = false ]; then
    echo -e "${YELLOW}Warning: Audio resource file not found. App may not work correctly.${NC}"
fi

# Create Info.plist
echo "Creating Info.plist..."
cat > "${CONTENTS_DIR}/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>com.btawake</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
EOF

# Make executable
chmod +x "${MACOS_DIR}/${APP_NAME}"

echo -e "${GREEN}✓ App bundle created: ${APP_BUNDLE}${NC}"
