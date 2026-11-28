#!/bin/bash
# Install the Mega Dev SDDM login theme system-wide.
# Copies the theme to /usr/share/sddm/themes/mega-dev and selects it
# through a drop-in that wins over the stock omarchy theme setting.
#
# Usage: sudo ./install.sh        (or: sudo extras/sddm/install.sh)
# The name sorts after omarchy's 99-omarchy-login.conf, which also
# sets Current=omarchy - sddm reads conf.d alphabetically, last one wins.
# Revert: sudo rm /etc/sddm.conf.d/zz-mega-dev-theme.conf
#         (the stock omarchy theme takes over again)

set -euo pipefail

if (( EUID != 0 )); then
  echo "Run with sudo: sudo $0" >&2
  exit 1
fi

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/mega-dev"
DST=/usr/share/sddm/themes/mega-dev

if [[ ! -f $SRC/Main.qml ]]; then
  echo "Theme directory not found: $SRC" >&2
  exit 1
fi

mkdir -p "$DST"
cp "$SRC"/*.png "$SRC"/Main.qml "$SRC"/metadata.desktop "$SRC"/theme.conf "$DST"/
echo "Installed theme files to $DST"

cat > /etc/sddm.conf.d/zz-mega-dev-theme.conf <<'CONF'
[Theme]
Current=mega-dev
CONF
echo "Wrote /etc/sddm.conf.d/zz-mega-dev-theme.conf"
echo
echo "The login screen switches on next logout or reboot."
echo "Preview without logout: sddm-greeter-qt6 --test-mode --theme $DST"
