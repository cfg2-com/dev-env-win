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

EDITOR=nano pass edit "$ENTRY"

