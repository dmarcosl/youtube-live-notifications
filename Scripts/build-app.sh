#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h:h}"
BUILD_DIR="$PROJECT_DIR/.build"
APP_BUNDLE="$PROJECT_DIR/dist/YouTube Live Notifications.app"
CONTENTS="$APP_BUNDLE/Contents"

cd "$PROJECT_DIR"
swift build -c release --product YouTubeLiveNotifications

mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources"
install -m 755 "$BUILD_DIR/release/YouTubeLiveNotifications" "$CONTENTS/MacOS/YouTube Live Notifications"
install -m 644 "$PROJECT_DIR/Resources/Info.plist" "$CONTENTS/Info.plist"

codesign --force --deep --sign - --identifier com.youtubelivenotifications.menubar "$APP_BUNDLE"
touch "$APP_BUNDLE"

echo "$APP_BUNDLE"
