#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h:h}"
FIXTURE_DIR="$(mktemp -d)"
trap 'rm -rf "$FIXTURE_DIR"' EXIT

git -C "$FIXTURE_DIR" init -q
mkdir -p "$FIXTURE_DIR/Tests"
print -- 'let url = "https://youtube.com/@example-channel/streams"' > "$FIXTURE_DIR/Tests/Fixture.swift"
git -C "$FIXTURE_DIR" add Tests/Fixture.swift

"$PROJECT_DIR/Scripts/check-repository-hygiene.sh" "$FIXTURE_DIR"

PERSONAL_HOME_PREFIX="/Users"
print -- "let path = \"$PERSONAL_HOME_PREFIX/example-person/private-file\"" >> "$FIXTURE_DIR/Tests/Fixture.swift"
git -C "$FIXTURE_DIR" add Tests/Fixture.swift

if "$PROJECT_DIR/Scripts/check-repository-hygiene.sh" "$FIXTURE_DIR" >/dev/null 2>&1; then
    print -u2 -- "FAIL: a personal home directory was accepted"
    exit 1
fi

print -- "✓ Repository hygiene"
