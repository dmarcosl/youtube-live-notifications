#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${1:-${0:A:h:h}}"
FAILED=0
MAC_HOME_PATTERN="/""Users/[^/]+/"
LINUX_HOME_PATTERN="/""home/[^/]+/"
WINDOWS_HOME_PATTERN='[A-Za-z]:\\'"Users"'\\[^\\]+\\'
HOME_PATH_PATTERN="$MAC_HOME_PATTERN|$LINUX_HOME_PATTERN|$WINDOWS_HOME_PATTERN"

while IFS= read -r -d '' RELATIVE_PATH; do
    case "$RELATIVE_PATH" in
        .build/*|.swiftpm/*|dist/*|*/.DS_Store|.DS_Store|*/xcuserdata/*|*.xcuserstate)
            print -u2 -- "Generated file must not be committed: $RELATIVE_PATH"
            FAILED=1
            continue
            ;;
    esac

    FILE_PATH="$PROJECT_DIR/$RELATIVE_PATH"
    [[ -f "$FILE_PATH" ]] || continue

    if LC_ALL=C grep -I -n -E "$HOME_PATH_PATTERN" "$FILE_PATH" >/dev/null 2>&1; then
        print -u2 -- "Personal home directory found in: $RELATIVE_PATH"
        FAILED=1
    fi

    if [[ "$RELATIVE_PATH" == Tests/* ]]; then
        NON_GENERIC_HANDLES="$(grep -I -n -E 'youtube\.com/@[A-Za-z0-9._-]+' "$FILE_PATH" 2>/dev/null | grep -v 'youtube\.com/@example-channel' || true)"
        if [[ -n "$NON_GENERIC_HANDLES" ]]; then
            print -u2 -- "Non-generic YouTube test fixture found in: $RELATIVE_PATH"
            FAILED=1
        fi
    fi
done < <(git -C "$PROJECT_DIR" ls-files --cached --others --exclude-standard -z)

if (( FAILED != 0 )); then
    exit 1
fi

print -- "Repository hygiene check passed"
