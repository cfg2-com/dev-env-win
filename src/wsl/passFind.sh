#!/usr/bin/env bash

if [ -z "$1" ]; then
    echo "Usage: $(basename "$0") <entry-name>"
    exit 1
fi

pass grep "$1"

