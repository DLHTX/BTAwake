# Makefile for BTAwake

APP_NAME = BTAwake
BUILD_DIR = build

.PHONY: build clean dmg app-bundle all

all: app-bundle dmg

build:
	@echo "Building $(APP_NAME) with Swift Package Manager..."
	@swift build -c release
	@echo "Build complete!"

app-bundle: build
	@echo "Creating app bundle..."
	@./create_app_bundle.sh
	@echo "App bundle created!"

clean:
	@echo "Cleaning build artifacts..."
	@rm -rf $(BUILD_DIR)
	@swift package clean
	@echo "Clean complete!"

dmg: app-bundle
	@echo "Creating DMG..."
	@./create_dmg.sh
	@echo "DMG creation complete!"

help:
	@echo "Available targets:"
	@echo "  build  - Build the application"
	@echo "  clean  - Clean build artifacts"
	@echo "  dmg    - Build and create DMG file"
	@echo "  all    - Build and create DMG (default)"
