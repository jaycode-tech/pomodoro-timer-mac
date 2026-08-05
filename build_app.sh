#!/bin/bash
set -e

APP_NAME="Pomodoro Timer"
BUNDLE_DIR="$APP_NAME.app"
CONTENTS_DIR="$BUNDLE_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "🔨 Building $APP_NAME..."

mkdir -p .module-cache
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# Compile executable with SwiftUI App framework lifecycle
swiftc -module-cache-path .module-cache \
       -sdk $(xcrun --show-sdk-path --sdk macosx) \
       -O \
       SoundManager.swift TimerManager.swift VisualEffectBlur.swift DynamicIslandView.swift CompletionView.swift PomodoroTimerApp.swift \
       -o "$MACOS_DIR/PomodoroTimer"

# Copy Info.plist and AppIcon.icns
cp Info.plist "$CONTENTS_DIR/Info.plist"
if [ -f AppIcon.icns ]; then
    cp AppIcon.icns "$RESOURCES_DIR/AppIcon.icns"
fi

echo "✅ App bundle created successfully at: $BUNDLE_DIR"
