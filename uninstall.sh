#!/usr/bin/env bash
set -euo pipefail

ZSHRC="$HOME/.zshrc"
CONFIG_DIR="$HOME/.config/htb-history"
BIN_DIR="$HOME/bin"

echo "[+] Uninstalling htb-history..."

if [[ -x "$BIN_DIR/htb-history-stop" ]]; then
    "$BIN_DIR/htb-history-stop" >/dev/null 2>&1 || true
fi

if [[ -f "$ZSHRC" ]]; then
    backup="$ZSHRC.bak.htb-history-uninstall.$(date '+%Y%m%d-%H%M%S')"
    cp "$ZSHRC" "$backup"
    echo "[+] Backed up ~/.zshrc to: $backup"

    perl -0pi -e 's/\n# >>> htb-history source >>>.*?# <<< htb-history source <<<\n/\n/s' "$ZSHRC"
    perl -0pi -e 's/\n# >>> htb-history autologging >>>.*?# <<< htb-history autologging <<<\n/\n/s' "$ZSHRC"
    perl -0pi -e 's/\n# >>> htb-history command markers >>>.*?# <<< htb-history command markers <<<\n/\n/s' "$ZSHRC"

    zsh -n "$ZSHRC" || {
        echo "[-] zsh syntax check failed after uninstall."
        echo "[!] Your backup is: $backup"
        exit 1
    }
fi

rm -f "$BIN_DIR"/htb-history-*
rm -f "$CONFIG_DIR/htb-history.zsh"
rm -f "$CONFIG_DIR/active.env"

rmdir "$CONFIG_DIR" 2>/dev/null || true

echo "[+] Uninstall completed."
echo "[!] Your history logs were NOT deleted."
echo
echo "Reload your shell with:"
echo "  source ~/.zshrc"
