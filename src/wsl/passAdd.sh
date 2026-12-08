#!/usr/bin/env bash

if [ -z "$1" ]; then
    echo "Usage: $(basename "$0") <entry-name>"
    exit 1
fi

echo "Enter the passwork/secret on the first line and additional meta data on subsequent lines."
pass insert -m "$1"

