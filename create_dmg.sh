#!/bin/bash

# Script to create DMG file for BTAwake macOS application

set -e

APP_NAME="BTAwake"
DMG_NAME="${APP_NAME}"
BUILD_DIR="build"
APP_PATH="${BUILD_DIR}/${APP_NAME}.app"
DMG_PATH="${BUILD_DIR}/${DMG_NAME}.dmg"
VOLUME_NAME="${APP_NAME}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Creating DMG for ${APP_NAME}...${NC}"

# Check if app exists
if [ ! -d "${APP_PATH}" ]; then
    echo -e "${RED}Error: ${APP_PATH} not found. Please build the app bundle first.${NC}"
    echo "Run: make app-bundle"
    echo "Or: ./create_app_bundle.sh"
    exit 1
fi

# Create temporary directory for DMG contents
TEMP_DMG_DIR="${BUILD_DIR}/dmg_temp"
rm -rf "${TEMP_DMG_DIR}"
mkdir -p "${TEMP_DMG_DIR}"

# Copy app to temp directory
echo "Copying app to temporary directory..."
cp -R "${APP_PATH}" "${TEMP_DMG_DIR}/"

# Create Applications symlink
echo "Creating Applications symlink..."
ln -s /Applications "${TEMP_DMG_DIR}/Applications"

# Create README or license file if needed
if [ -f "README.md" ]; then
    cp "README.md" "${TEMP_DMG_DIR}/README.txt"
fi

# Calculate size needed (app size + 20MB for overhead)
APP_SIZE=$(du -sk "${TEMP_DMG_DIR}" | cut -f1)
DMG_SIZE=$((APP_SIZE + 20480))

# Remove old DMG if exists
rm -f "${DMG_PATH}"

# Create DMG
echo "Creating DMG image..."
hdiutil create -srcfolder "${TEMP_DMG_DIR}" \
    -volname "${VOLUME_NAME}" \
    -fs HFS+ \
    -fsargs "-c c=64,a=16,e=16" \
    -format UDRW \
    -size ${DMG_SIZE}k \
    "${DMG_PATH}.temp.dmg"

# Mount the DMG
echo "Mounting DMG..."
MOUNT_DIR="/Volumes/${VOLUME_NAME}"
DEVICE=$(hdiutil attach -readwrite -noverify -noautoopen "${DMG_PATH}.temp.dmg" | \
    egrep '^/dev/' | sed 1q | awk '{print $1}')

# Wait for mount
sleep 2

# Set DMG window properties
echo "Setting DMG window properties..."
echo '
    tell application "Finder"
        tell disk "'${VOLUME_NAME}'"
            open
            set current view of container window to icon view
            set toolbar visible of container window to false
            set statusbar visible of container window to false
            set the bounds of container window to {400, 100, 920, 420}
            set viewOptions to the icon view options of container window
            set arrangement of viewOptions to not arranged
            set icon size of viewOptions to 72
            delay 1
            set position of item "'${APP_NAME}.app'" of container window to {160, 205}
            set position of item "Applications" of container window to {360, 205}
            close
            open
            update without registering applications
            delay 2
        end tell
    end tell
' | osascript

# Unmount
echo "Unmounting DMG..."
hdiutil detach "${DEVICE}"

# Convert to compressed read-only DMG
echo "Compressing DMG..."
hdiutil convert "${DMG_PATH}.temp.dmg" \
    -format UDZO \
    -imagekey zlib-level=9 \
    -o "${DMG_PATH}"

# Remove temporary files
rm -f "${DMG_PATH}.temp.dmg"
rm -rf "${TEMP_DMG_DIR}"

echo -e "${GREEN}✓ DMG created successfully: ${DMG_PATH}${NC}"
echo -e "${GREEN}File size: $(du -h "${DMG_PATH}" | cut -f1)${NC}"
