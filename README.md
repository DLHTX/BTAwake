# BTAwake

A macOS application that prevents Bluetooth speakers from auto-disconnecting by playing a silent audio every 10 minutes.

## Features

- 🎵 Plays silent audio every 10 minutes to keep Bluetooth speakers active
- 🚀 Launch at login option
- 🎛️ Simple menu bar interface
- ⚡ Lightweight and efficient

## Requirements

- macOS 13.0 or later (required for MenuBarExtra API)
- Xcode 14.0 or later
- Swift 5.9 or later

## Setup

### Configure Xcode Developer Directory

If you encounter the error `xcodebuild requires Xcode`, you need to switch from Command Line Tools to Xcode:

```bash
# Run the setup script (requires password)
./setup_xcode.sh

# Or manually:
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
```

## Building

### Option 1: Using Swift Package Manager

The project is organized as a Swift Package:

```bash
# Build the project
swift build

# Run the application
swift run
```

### Option 2: Using Xcode

1. Open Xcode and create a new macOS App project
2. Set the following:
   - Product Name: `BTAwake`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - Minimum Deployment: `macOS 13.0` (required for MenuBarExtra)
3. Copy all Swift files from `Sources/BTAwake/` to your Xcode project:
   - `BTAwakeApp.swift`
   - `AudioManager.swift`
   - `LaunchAgentManager.swift`
   - `ContentView.swift`
4. Add `1-second-of-silence.mp3` from `Resources/` to the project and ensure it's added to the target's "Copy Bundle Resources"
5. Replace the default `Info.plist` with the provided one, or configure:
   - Set `LSUIElement` to `YES` (to hide from Dock)
6. Build and run the project (⌘R)

**Note**: The project structure follows Swift Package Manager conventions:
- Source files: `Sources/BTAwake/`
- Resources: `Resources/` (or `Sources/BTAwake/` for SPM)

## Usage

1. Launch the application
2. The app will appear in the menu bar
3. Click the menu bar icon to access controls:
   - Toggle "Launch at Login" to enable/disable auto-start
   - Use "Start"/"Stop" to control the audio playback
   - Click "Quit" to exit the application

## How It Works

The application uses a timer to play a silent audio file every 10 minutes. This keeps the Bluetooth audio connection active, preventing speakers from automatically disconnecting due to inactivity.

## Building DMG Package

### Prerequisites

The project uses Swift Package Manager. Make sure you have Swift 5.9+ installed.

### Method 1: Using Make (Recommended)

```bash
# Build app bundle and create DMG in one step
make dmg
```

This will:
1. Build the app with Swift Package Manager
2. Create the .app bundle
3. Create the DMG file

The DMG file will be created at `build/BTAwake.dmg`

### Method 2: Step by Step

```bash
# Step 1: Build the app bundle
make app-bundle
# Or: ./create_app_bundle.sh

# Step 2: Create DMG
./create_dmg.sh
```

### Method 3: Using Xcode (Alternative)

If you prefer using Xcode:
1. Create an Xcode project from the Swift Package
2. Build the app in Xcode
3. Use the DMG script with the Xcode-built app

### Available Make Targets

```bash
make build        # Build with Swift Package Manager (release)
make app-bundle   # Create .app bundle from SPM build
make dmg          # Build app bundle and create DMG
make clean        # Clean all build artifacts
make all          # Build app bundle and create DMG (default)
```

### DMG Features

The created DMG includes:
- The BTAwake.app application
- A symlink to /Applications for easy installation
- Optimized window layout and icon positioning
- Compressed format for smaller file size

## License

MIT
