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

## License note

`Mega-Dev-Dark` contains modified icons derived from the GPL-3.0-licensed Yaru
icon theme. Yaru remains Copyright its authors. These extras are distributed
under the repository's GPL-3.0 license.
