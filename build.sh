#!/bin/bash

# Build script for BTAwake macOS application

echo "Building BTAwake..."

# Create Xcode project if it doesn't exist
if [ ! -d "BTAwake.xcodeproj" ]; then
    echo "Creating Xcode project..."
    # Note: You'll need to create the Xcode project manually or use xcodegen
    echo "Please create an Xcode project and add all Swift files and the audio file."
    exit 1
fi

# Build the project
xcodebuild -project BTAwake.xcodeproj \
    -scheme BTAwake \
    -configuration Release \
    -derivedDataPath build

echo "Build complete!"
