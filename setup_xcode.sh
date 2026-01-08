#!/bin/bash

# Script to setup Xcode developer directory

echo "Checking Xcode installation..."

if [ ! -d "/Applications/Xcode.app" ]; then
    echo "Error: Xcode.app not found in /Applications"
    echo "Please install Xcode from the App Store first."
    exit 1
fi

echo "Switching to Xcode developer directory..."
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer

if [ $? -eq 0 ]; then
    echo "✓ Successfully switched to Xcode developer directory"
    echo "Current developer directory:"
    xcode-select -p
else
    echo "✗ Failed to switch developer directory"
    exit 1
fi

# Accept Xcode license if needed
echo "Checking Xcode license..."
if ! sudo xcodebuild -license check 2>/dev/null; then
    echo "Xcode license needs to be accepted. Please run:"
    echo "  sudo xcodebuild -license accept"
fi
