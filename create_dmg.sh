#!/bin/bash
set -e

APP_NAME="Pomodoro Timer"
FINAL_DMG="Pomodoro Timer.dmg"
STAGE_DIR="scratch_installer"

echo "🔨 Rebuilding $APP_NAME bundle..."
./build_app.sh

echo "📦 Preparing DMG staging directory..."
rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR"

# Copy App to Staging
cp -R "$APP_NAME.app" "$STAGE_DIR/"

# Create symlink to /Applications for Drag-and-Drop Installation
ln -s /Applications "$STAGE_DIR/Applications"

echo "💿 Creating $FINAL_DMG..."
rm -f "$FINAL_DMG"

hdiutil create -volname "$APP_NAME by Mate Apps" \
               -srcfolder "$STAGE_DIR" \
               -ov \
               -format UDZO \
               "$FINAL_DMG"

# Cleanup staging directory
rm -rf "$STAGE_DIR"

echo "🎉 DMG successfully generated at: $(pwd)/$FINAL_DMG"
