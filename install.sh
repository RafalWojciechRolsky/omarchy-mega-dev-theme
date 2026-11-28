#!/bin/bash
# Mega Dev for Omarchy - reference installer for the standard case.
#
# Installs the base theme and, interactively, the optional extras:
# icons, theme hooks, screensaver branding, SDDM login theme, Plymouth.
#
# This script covers the common path. Machines differ - if yours does not
# match, point an agent at this repository: SKILL.md describes the same
# installation declaratively, with verification and adaptation guidance.
#
# Usage: ./install.sh   (run as your user, it asks before any sudo)
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="$HOME/.config/omarchy/themes/mega-dev"
STAMP=$(date +%Y%m%d-%H%M%S)
GREEN=$'\033[32m'; DIM=$'\033[2m'; BOLD=$'\033[1m'; RESET=$'\033[0m'

say()  { printf '%s==>%s %s\n' "$GREEN" "$RESET" "$1"; }
skip() { printf '    %sskipped - %s%s\n' "$DIM" "$1" "$RESET"; }
backup() {
  local file="$1"
  if [[ -e $file || -L $file ]]; then
    cp -a "$file" "$file.bak-$STAMP"
    echo "    backup: $file.bak-$STAMP"
  fi
}
ask() {
  local prompt="$1" answer
  read -r -p "$(printf '%s?%s %s [y/N] ' "$BOLD" "$RESET" "$prompt")" answer || true
  [[ ${answer,,} == y* ]]
}

if [[ ! -d $REPO/extras/icons/Mega-Dev-Dark ]]; then
  echo "Run this script from the omarchy-mega-dev-theme repository checkout." >&2
  exit 1
fi

# ---------- 1. base theme ----------
if [[ -d $THEME_DIR ]]; then
  skip "base theme already installed"
else
  say "Installing base theme with omarchy theme install"
  omarchy theme install https://github.com/RafalWojciechRolsky/omarchy-mega-dev-theme
fi

# ---------- 2. icons ----------
say "Installing Mega-Dev-Dark icons"
mkdir -p "$HOME/.local/share/icons"
if [[ -d $HOME/.local/share/icons/Mega-Dev-Dark ]]; then
  backup "$HOME/.local/share/icons/Mega-Dev-Dark"
  rm -rf "$HOME/.local/share/icons/Mega-Dev-Dark"
fi
cp -a "$REPO/extras/icons/Mega-Dev-Dark" "$HOME/.local/share/icons/"
gtk-update-icon-cache -q "$HOME/.local/share/icons/Mega-Dev-Dark" 2>/dev/null || true
backup "$THEME_DIR/icons.theme"
printf 'Mega-Dev-Dark\n' > "$THEME_DIR/icons.theme"
gsettings set org.gnome.desktop.interface icon-theme Mega-Dev-Dark 2>/dev/null || true

# ---------- 3. hooks ----------
say "Installing theme-set hooks (sharp corners, black GTK)"
mkdir -p "$HOME/.config/omarchy/hooks/theme-set.d"
for hook in 20-mega-dev-corners 21-mega-dev-gtk; do
  target="$HOME/.config/omarchy/hooks/theme-set.d/$hook"
  backup "$target"
  cp "$REPO/extras/hooks/$hook" "$target"
  chmod +x "$target"
done

# ---------- 4. screensaver branding ----------
say "Installing screensaver branding"
mkdir -p "$HOME/.config/omarchy/branding"
backup "$HOME/.config/omarchy/branding/screensaver.txt"
cp "$REPO/extras/branding/screensaver.txt" "$HOME/.config/omarchy/branding/screensaver.txt"

# ---------- re-apply theme so staging picks up icons.theme ----------
if command -v omarchy >/dev/null; then
  say "Re-applying theme to stage the new settings"
  omarchy theme set mega-dev >/dev/null 2>&1 || true
fi

# ---------- 5. SDDM login theme (optional, sudo) ----------
echo
if ask "Install the SDDM login theme system-wide? (uses sudo)"; then
  sudo "$REPO/extras/sddm/install.sh"
else
  skip "SDDM login theme"
fi

# ---------- 6. Plymouth boot screen (optional, sudo inside) ----------
echo
if ask "Apply mega-dev to the Plymouth boot screen? (rebuilds initcpio)"; then
  omarchy-plymouth-set-by-theme mega-dev
else
  skip "Plymouth boot screen"
fi

echo
say "Done. Verify the login theme without logging out:"
echo "    sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/mega-dev"
echo "Preview the screensaver any time:  omarchy-launch-screensaver"
echo "Rollback instructions: extras/README.md"
