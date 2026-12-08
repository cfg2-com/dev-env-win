#!/usr/bin/env bash

set -euo pipefail

if [ "${EUID:-$(id -u)}" -eq 0 ]; then
    echo "Run this script as your WSL user, not as root." >&2
    exit 1
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source_dir="$(dirname -- "$script_dir")"
bin_dir="$HOME/bin"
bashrc="$HOME/.bashrc"

scripts=(
    "passAdd.sh"
    "passCopy.sh"
    "passDel.sh"
    "passEdit.sh"
    "passFind.sh"
)

mkdir -p "$bin_dir"

for script in "${scripts[@]}"; do
    cp "$source_dir/$script" "$bin_dir/$script"
    chmod +x "$bin_dir/$script"
done

echo "Installed ${#scripts[@]} pass scripts in $bin_dir."
echo
echo "Add aliases to $bashrc with:"
echo
cat <<'EOF'
cat >> "$HOME/.bashrc" <<'ALIASES'
# === pass script aliases ===
alias passa='$HOME/bin/passAdd.sh'
alias passi='$HOME/bin/passAdd.sh'
alias passc='$HOME/bin/passCopy.sh'
alias passd='$HOME/bin/passDel.sh'
alias passr='$HOME/bin/passDel.sh'
alias passe='$HOME/bin/passEdit.sh'
alias passu='$HOME/bin/passEdit.sh'
alias passf='$HOME/bin/passFind.sh'
# === end pass script aliases ===
ALIASES
source "$HOME/.bashrc"
EOF
echo

read -r -p "Add these aliases to $bashrc now? [y/N] " response
if [[ "$response" =~ ^[Yy]$ ]]; then
    touch "$bashrc"
    sed -i \
        '/^# === pass script aliases ===$/,/^# === end pass script aliases ===$/d' \
        "$bashrc"
    cat >> "$bashrc" <<'EOF'

# === pass script aliases ===
alias passa='$HOME/bin/passAdd.sh'
alias passi='$HOME/bin/passAdd.sh'
alias passc='$HOME/bin/passCopy.sh'
alias passd='$HOME/bin/passDel.sh'
alias passr='$HOME/bin/passDel.sh'
alias passe='$HOME/bin/passEdit.sh'
alias passu='$HOME/bin/passEdit.sh'
alias passf='$HOME/bin/passFind.sh'
# === end pass script aliases ===
EOF
    if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
        # shellcheck disable=SC1090
        source "$bashrc"
        echo "Aliases added and $bashrc reloaded."
    else
        echo "Aliases added to $bashrc."
        echo "Reload your current shell with: source \"$bashrc\""
    fi
else
    echo "Aliases were not added. Add them manually if desired or rerun this script to add them."
fi
