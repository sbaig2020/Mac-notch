#!/bin/bash
# One run: build patched Atoll, back up the installed one, install, apply settings, launch.
cd "$(dirname "$0")" || exit 1
if ! xcodebuild -version >/dev/null 2>&1; then
  echo "Full Xcode is not ready. Install Xcode from the App Store, open it once, then run:"
  echo "  sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
  exit 1
fi
if ! xcrun metal --version >/dev/null 2>&1; then
  echo "Downloading Apple's Metal Toolchain (one time only)..."
  xcodebuild -downloadComponent MetalToolchain || { echo "Metal Toolchain download failed. Nothing was changed."; exit 1; }
fi
# Sign with a stable "Apple Development" identity when one exists, so macOS keeps Atoll's
# permissions (Bluetooth, Documents...) across rebuilds. Falls back to ad-hoc signing.
SIGN=$(security find-identity -v -p codesigning 2>/dev/null | sed -n 's/.*"\(Apple Development:[^"]*\)".*/\1/p' | head -1)
SIGN=${SIGN:--}
echo "Signing identity: $SIGN"
echo "Building (this can take several minutes)..."
if ! xcodebuild -project DynamicIsland.xcodeproj -scheme DynamicIsland -configuration Release \
  -derivedDataPath build CODE_SIGN_IDENTITY="$SIGN" CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM="" \
  PROVISIONING_PROFILE_SPECIFIER="" build > build.log 2>&1; then
  echo "Build failed. Nothing was changed. Errors:"; grep -E "error:" build.log | head -20; tail -5 build.log; exit 1
fi
APP="build/Build/Products/Release/Atoll.app"
[ -d "$APP" ] || { echo "Built app not found. Nothing was changed."; exit 1; }
ID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Contents/Info.plist") || exit 1

osascript -e 'quit app "Atoll"' >/dev/null 2>&1; sleep 2
if [ -d /Applications/Atoll.app ]; then
  BACKUP="../Atoll-backup-$(date +%Y%m%d-%H%M%S).app"
  mv /Applications/Atoll.app "$BACKUP" || { echo "Could not back up the old app. Stopping."; exit 1; }
  echo "Old app saved to $BACKUP"
fi
ditto "$APP" /Applications/Atoll.app || { echo "Install failed. Your old app is in the project folder."; exit 1; }

# First install only: seed my preferred defaults. After that, everything is changed in the app's Settings.
if ! defaults read "$ID" customDefaultsApplied >/dev/null 2>&1; then
  for key in showBatteryIndicator openShelfByDefault openLastTabByDefault showCalendar enableMicrophoneDetection enableMinimalisticUI SUEnableAutomaticChecks SUAutomaticallyUpdate; do
    defaults write "$ID" "$key" -bool false
  done
  for key in enableClipboardManager dynamicShelf expandedDragDetection; do
    defaults write "$ID" "$key" -bool true
  done
  defaults write "$ID" quickShareProvider -string "AirDrop"
  defaults write "$ID" clipboardHistorySize -int 50
  defaults write "$ID" enableLLMUsageFeature -bool false
  # Color picker hotkey off by default (Cmd+Shift+P clashes with VS Code); set one in Settings > Shortcuts.
  for k in colorPickerPanel clipboardHistoryPanel screenAssistantPanel toggleSneakPeek toggleNotchOpen toggleTerminalTab startDemoTimer; do
    defaults delete "$ID" "KeyboardShortcuts_$k" 2>/dev/null
  done
  defaults write "$ID" customDefaultsApplied -bool true
fi

open /Applications/Atoll.app
echo "Done. Atoll is installed and running."
