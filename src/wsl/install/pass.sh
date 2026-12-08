#!/usr/bin/env bash

set -euo pipefail

if [ "${EUID:-$(id -u)}" -eq 0 ]; then
    echo "Run this script as your WSL user, not as root." >&2
    exit 1
fi

if [ ! -f /etc/debian_version ]; then
    echo "This installer requires a Debian-based WSL distribution." >&2
    exit 1
fi

echo "==> Installing pass, GnuPG, and xclip..."
sudo apt-get update
sudo apt-get install -y pass gnupg xclip

secret_key_fingerprints() {
    gpg --batch --with-colons --list-secret-keys 2>/dev/null |
        awk -F: '
            $1 == "sec" { primary = 1; next }
            primary && $1 == "fpr" { print $10; primary = 0 }
        '
}

key_description() {
    local fingerprint="$1"
    local uid

    uid="$(
        gpg --batch --with-colons --list-secret-keys "$fingerprint" 2>/dev/null |
            awk -F: '$1 == "uid" { print $10; exit }'
    )"

    if [ -n "$uid" ]; then
        printf '%s (%s)' "$fingerprint" "$uid"
    else
        printf '%s' "$fingerprint"
    fi
}

mapfile -t fingerprints_before < <(secret_key_fingerprints)

if [ "${#fingerprints_before[@]}" -eq 0 ]; then
    echo
    echo "No secret GPG key was found for $USER."
    echo "Follow the prompts to create one. The key protects all entries in pass."
    gpg --full-generate-key
fi

mapfile -t fingerprints < <(secret_key_fingerprints)

if [ "${#fingerprints[@]}" -eq 0 ]; then
    echo "No secret GPG key is available; pass cannot be initialized." >&2
    exit 1
fi

if [ "${#fingerprints[@]}" -eq 1 ]; then
    selected_fingerprint="${fingerprints[0]}"
else
    echo
    echo "Select the GPG key to use for pass:"
    for index in "${!fingerprints[@]}"; do
        printf '  %d) %s\n' "$((index + 1))" "$(key_description "${fingerprints[index]}")"
    done

    while true; do
        read -r -p "Key number [1-${#fingerprints[@]}]: " selection
        if [[ "$selection" =~ ^[0-9]+$ ]] &&
            [ "$selection" -ge 1 ] &&
            [ "$selection" -le "${#fingerprints[@]}" ]; then
            selected_fingerprint="${fingerprints[$((selection - 1))]}"
            break
        fi
        echo "Enter a number between 1 and ${#fingerprints[@]}." >&2
    done
fi

store_dir="${PASSWORD_STORE_DIR:-$HOME/.password-store}"

if [ -f "$store_dir/.gpg-id" ]; then
    echo "==> pass is already initialized at $store_dir; leaving existing recipients unchanged."
else
    echo "==> Initializing pass with $(key_description "$selected_fingerprint")..."
    pass init "$selected_fingerprint"
fi

echo
echo "pass is ready for $USER. Passwords will be stored in $store_dir."
echo "Run 'pass insert service/account' to add your first entry."