#!/usr/bin/env bash

if [ -z "$1" ]; then
    echo "Usage: $(basename "$0") <entry-name>"
    exit 1
fi

ENTRY="$1"
STORE_DIR="${PASSWORD_STORE_DIR:-$HOME/.password-store}"

if [ ! -f "$STORE_DIR/$ENTRY.gpg" ]; then
    echo "Entry '$ENTRY' does not exist." >&2
    exit 1
fi

PASSWORD="$(pass show "$ENTRY" | head -n 1 | tr -d '\n')"

if command -v clip.exe >/dev/null 2>&1; then
    printf '%s' "$PASSWORD" | clip.exe
elif command -v xclip >/dev/null 2>&1; then
    printf '%s' "$PASSWORD" | xclip -selection clipboard
else
    echo "No clipboard utility found. Install xclip or make clip.exe available in PATH." >&2
    exit 1
fi

echo "The password for $ENTRY should now be on your clipboard to paste"
