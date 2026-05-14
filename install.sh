#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
SCRIPTS_DIR="$PROJECT_DIR/scripts"
ZSH_MODULE_SRC="$PROJECT_DIR/zsh/htb-history.zsh"

BIN_DIR="$HOME/bin"
CONFIG_DIR="$HOME/.config/htb-history"
ZSHRC="$HOME/.zshrc"

required_commands=(bash zsh python3 script flock base64 sed perl)

echo "[+] Checking requirements..."

for cmd in "${required_commands[@]}"; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "[-] Missing dependency: $cmd"
        exit 1
    fi
done

if [[ ! -d "$SCRIPTS_DIR" ]]; then
    echo "[-] Missing scripts directory: $SCRIPTS_DIR"
    exit 1
fi

if [[ ! -f "$ZSH_MODULE_SRC" ]]; then
    echo "[-] Missing zsh module: $ZSH_MODULE_SRC"
    exit 1
fi

mkdir -p "$BIN_DIR" "$CONFIG_DIR"

echo "[+] Installing commands into: $BIN_DIR"
install -m 0755 "$SCRIPTS_DIR"/htb-history-* "$BIN_DIR"/

echo "[+] Installing zsh integration into: $CONFIG_DIR/htb-history.zsh"
install -m 0644 "$ZSH_MODULE_SRC" "$CONFIG_DIR/htb-history.zsh"

touch "$ZSHRC"
backup="$ZSHRC.bak.htb-history.$(date '+%Y%m%d-%H%M%S')"
cp "$ZSHRC" "$backup"

echo "[+] Backed up ~/.zshrc to: $backup"

# Remove old inline blocks or previous managed source block.
perl -0pi -e 's/\n# >>> htb-history autologging >>>.*?# <<< htb-history autologging <<<\n/\n/s' "$ZSHRC"
perl -0pi -e 's/\n# >>> htb-history command markers >>>.*?# <<< htb-history command markers <<<\n/\n/s' "$ZSHRC"
perl -0pi -e 's/\n# >>> htb-history source >>>.*?# <<< htb-history source <<<\n/\n/s' "$ZSHRC"

# Ensure ~/bin is in PATH.
if ! grep -qxF 'export PATH="$HOME/bin:$PATH"' "$ZSHRC"; then
    {
        echo
        echo '# User local scripts'
        echo 'export PATH="$HOME/bin:$PATH"'
    } >> "$ZSHRC"
fi

cat >> "$ZSHRC" <<'ZSHRC_BLOCK'

# >>> htb-history source >>>
source "$HOME/.config/htb-history/htb-history.zsh"
# <<< htb-history source <<<
ZSHRC_BLOCK

if ! zsh -n "$ZSHRC"; then
    echo "[-] zsh syntax check failed. Restoring previous ~/.zshrc"
    mv "$backup" "$ZSHRC"
    exit 1
fi

echo "[+] Installation completed successfully."
echo
echo "Next steps:"
echo "  source ~/.zshrc"
echo "  htb-history-start -o \"\$HOME/labs/example\" -a \"10.10.10.10\" -d \"test session\""
echo
echo "Open a new terminal after starting a session to begin logging."


