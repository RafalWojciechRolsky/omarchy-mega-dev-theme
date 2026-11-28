# Optional Mega Dev extras

These files reproduce the full desktop setup beyond the safe base theme. They
are optional. Omarchy does not install icon themes or automation hooks
automatically from a theme repository, so copy them deliberately.

## Mega-Dev-Dark icons

The base theme uses stock `Yaru-dark` icons so a fresh install cannot end up
pointing at an icon theme that does not exist yet. To use the custom charcoal
and crimson icons:

```bash
mkdir -p ~/.local/share/icons
cp -a extras/icons/Mega-Dev-Dark ~/.local/share/icons/
gtk-update-icon-cache -q ~/.local/share/icons/Mega-Dev-Dark 2>/dev/null || true
printf 'Mega-Dev-Dark\n' > ~/.config/omarchy/themes/mega-dev/icons.theme
gsettings set org.gnome.desktop.interface icon-theme Mega-Dev-Dark
omarchy theme set mega-dev
```

The commands assume the theme was installed under its normal name, `mega-dev`.
Run them from the repository checkout or from the installed theme directory.

## Sharp corners hook

The hook enables sharp corners when `mega-dev` is selected and restores the
previous corner mode when another theme is selected.

```bash
mkdir -p ~/.config/omarchy/hooks/theme-set.d
cp extras/hooks/20-mega-dev-corners ~/.config/omarchy/hooks/theme-set.d/
chmod +x ~/.config/omarchy/hooks/theme-set.d/20-mega-dev-corners
omarchy theme set mega-dev
```

Without the hook, you can still force sharp corners manually:

```bash
omarchy hyprland corners sharp
```

Return to the theme/personal setting with:

```bash
omarchy hyprland corners theme
```

## Black GTK hook

The hook writes black GTK colors while `mega-dev` is active and removes them
when another theme is selected. It restarts Nautilus so file-manager windows
pick up the change.

```bash
mkdir -p ~/.config/omarchy/hooks/theme-set.d
cp extras/hooks/21-mega-dev-gtk ~/.config/omarchy/hooks/theme-set.d/
chmod +x ~/.config/omarchy/hooks/theme-set.d/21-mega-dev-gtk
omarchy theme set mega-dev
```

## Screensaver branding

Omarchy renders `~/.config/omarchy/branding/screensaver.txt` with terminal
text effects when the screensaver runs. The stock file shows the Omarchy
wordmark. `extras/branding/screensaver.txt` carries the Mega Dev pixel
wordmark, converted pixel-perfectly from the theme logo.

```bash
cp ~/.config/omarchy/branding/screensaver.txt ~/.config/omarchy/branding/screensaver.txt.bak
cp extras/branding/screensaver.txt ~/.config/omarchy/branding/screensaver.txt
```

Test it with `omarchy-launch-screensaver` and press any key to exit.

## SDDM login theme

`extras/sddm/mega-dev` is a pixel-art login theme for SDDM: pure black
background, the Mega Dev wordmark, sharp-corner password box and a pixel
padlock. Install it system-wide with:

```bash
sudo extras/sddm/install.sh
```

The script copies the theme to `/usr/share/sddm/themes/mega-dev` and selects
it through `/etc/sddm.conf.d/zz-mega-dev-theme.conf`. Preview without logging
out:

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/mega-dev
```

Revert to the stock Omarchy login theme:

```bash
sudo rm /etc/sddm.conf.d/zz-mega-dev-theme.conf
```

## Plymouth boot screen

The theme's `unlock.png` doubles as the boot-screen logo. Omarchy can apply
it, with the theme's background and foreground colors, to the Plymouth boot
and disk-encryption password screen:

```bash
sudo omarchy-plymouth-set-by-theme mega-dev
```

## License note

`Mega-Dev-Dark` contains modified icons derived from the GPL-3.0-licensed Yaru
icon theme. Yaru remains Copyright its authors. These extras are distributed
under the repository's GPL-3.0 license.
