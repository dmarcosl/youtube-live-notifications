#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h:h}"
EXPECTED_NAME="YouTube-Live-Notifications-v0.1-macOS.zip"
ACTUAL_NAME="$("$PROJECT_DIR/Scripts/package-release.sh" --archive-name)"

if [[ "$ACTUAL_NAME" != "$EXPECTED_NAME" ]]; then
    print -u2 -- "FAIL: expected '$EXPECTED_NAME', got '$ACTUAL_NAME'"
    exit 1
fi

print -- "✓ Release archive name"
