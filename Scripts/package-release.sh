#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h:h}"
INFO_PLIST="$PROJECT_DIR/Resources/Info.plist"
APP_NAME="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' "$INFO_PLIST")"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$INFO_PLIST")"
ARCHIVE_NAME="${APP_NAME// /-}-v${VERSION}-macOS.zip"
ARCHIVE_PATH="$PROJECT_DIR/dist/$ARCHIVE_NAME"

if [[ "${1:-}" == "--archive-name" ]]; then
    print -- "$ARCHIVE_NAME"
    exit 0
fi

"$PROJECT_DIR/Scripts/build-app.sh"
rm -f "$ARCHIVE_PATH"
ditto -c -k --sequesterRsrc --keepParent \
    "$PROJECT_DIR/dist/$APP_NAME.app" \
    "$ARCHIVE_PATH"

print -- "$ARCHIVE_PATH"
