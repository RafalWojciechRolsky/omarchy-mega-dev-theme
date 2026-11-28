---
name: omarchy-mega-dev-install
description: Install the Mega Dev Omarchy theme and its optional extras (icons, hooks, screensaver branding, SDDM login theme, Plymouth boot screen) on a live Omarchy system. Use when a user asks to install, set up, or enable the mega-dev theme or any part of it. The skill is declarative - verify goal states rather than replay steps blindly, because every machine differs.
---

# Install Mega Dev for Omarchy

This skill installs the Mega Dev theme experience. The theme proper is only
the first component; the rest are optional extras at three privilege levels.
Work state-based: check what is already true, change only what is missing,
verify every goal state after reaching it.

## Ground rules

- Never overwrite an existing user file without a timestamped backup next to
  the original. This covers `screensaver.txt`, `icons.theme`, existing hooks,
  and any pre-existing `Mega-Dev-Dark` icon directory.
- Never run `omarchy-plymouth-set` or `omarchy-plymouth-set-by-theme` under
  sudo or as root. They refuse and fail half-way. Run them as the user; they
  elevate internally.
- Never assume the terminal emulator, the omarchy version, or exact paths.
  Detect first. If reality differs from the reference implementation below,
  adapt and tell the user what you adapted.
- Never mark a goal state done without running its verification step.
- Never flatten, delete, or modify anything outside the files this skill
  owns. Icon symlinks inside the shipped theme are already flattened in this
  repository - do not re-introduce symlinks when copying.

## Decision points - always ask the user first

1. Any system-level change (SDDM theme, Plymouth). These need sudo and are
   visible to every user of the machine. Ask once per component, not per command.
2. Replacing a customized file the user evidently edited (a branding file
   that is neither stock omarchy nor mega-dev content).
3. Any adaptation that deviates from the reference implementation for
   reasons beyond path or terminal differences.

## Components

Install in this order. Each component is independent - skipping one must not
affect the others.

### 1. Base theme (required)

Goal state:
- `omarchy theme list` or the themes directory shows `mega-dev` installed.
- The active theme is mega-dev, or the user chose to only install without
  activating.

Reference implementation:
```
omarchy theme install https://github.com/RafalWojciechRolsky/omarchy-mega-dev-theme
```
The install command applies the theme. Do not follow it with
`omarchy theme set mega-dev` - re-setting immediately only rotates the
wallpaper.

Verify:
- The staged theme directory contains `colors.toml`, three backgrounds, and
  an `icons.theme` pointing at `Yaru-dark` (the safe stock default).
- No files were reported as ignored during staging. If `hyprland.lua` or
  `.lua` files appear in the source, their absence from staging is correct
  and expected, not an error.

### 2. Mega-Dev-Dark icons (optional, user-level)

Goal state:
- `~/.local/share/icons/Mega-Dev-Dark/` is a real directory tree copied from
  `extras/icons/Mega-Dev-Dark` in this repository, with no symlinks inside.
- The icon cache is refreshed.
- `icons.theme` inside the active mega-dev theme directory contains exactly
  `Mega-Dev-Dark`.
- `gsettings get org.gnome.desktop.interface icon-theme` reports Mega-Dev-Dark.

Verify:
- `test -f ~/.local/share/icons/Mega-Dev-Dark/index.theme` passes.
- `find ~/.local/share/icons/Mega-Dev-Dark -type l` prints nothing.
- Reading back the gsettings key returns the new value.
- Re-apply the theme (`omarchy theme set mega-dev`) if the icons.theme edit
  happened after the theme was already active, so staging picks it up.

### 3. Theme hooks: sharp corners and black GTK (optional, user-level)

Goal state:
- `~/.config/omarchy/hooks/theme-set.d/20-mega-dev-corners` and
  `21-mega-dev-gtk` exist, are executable, and are copies of this repo's
  `extras/hooks/` files.
- While mega-dev is the active theme, window corners are sharp.

Verify:
- Both files have the executable bit.
- After re-applying the theme, the hook effects are visible or the corner
  state reports sharp. If a hook errors, read it - they are short shell
  scripts - and adapt rather than forcing.

### 4. Screensaver branding (optional, user-level)

Goal state:
- `~/.config/omarchy/branding/screensaver.txt` contains the Mega Dev pixel
  wordmark from `extras/branding/screensaver.txt`.
- The previous content survives as a timestamped backup in the same directory.

Verify:
- The file content matches the repo file exactly.
- Offer to run `omarchy-launch-screensaver` so the user can see it. Any key
  exits. The screensaver only supports alacritty, ghostty, foot, and kitty -
  if the user runs something else, say the branding is installed but the
  omarchy screensaver will not use their terminal.

### 5. SDDM login theme (optional, system-level, sudo)

Goal state:
- `/usr/share/sddm/themes/mega-dev/` contains the theme files from
  `extras/sddm/mega-dev`.
- Exactly one drop-in in `/etc/sddm.conf.d/` selects `Current=mega-dev`,
  and its filename sorts after every other file that sets a `Current` theme.
  On stock omarchy the trap is `99-omarchy-login.conf` - a name like
  `20-*.conf` loses against it, because sddm reads the directory in
  alphabetical order and the last setting wins. Use `zz-mega-dev-theme.conf`.

Verify:
- `ls /etc/sddm.conf.d/` shows the drop-in as the last theme-setting entry.
- `sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/mega-dev`
  runs without QML errors. The window appears on the live session - warn
  the user before launching it, and close it after a few seconds.
- The real screen only shows at next logout. Say so.

The reference implementation is `sudo extras/sddm/install.sh` from the repo
checkout. Prefer it over hand-rolled commands when the layout matches.

### 6. Plymouth boot screen (optional, system-level, sudo inside)

Goal state:
- `omarchy-plymouth-current` prints `mega-dev`.

Verify:
- That exact command. It compares the installed boot logo byte-for-byte.
- The rebuild of initcpio/UKI takes a minute and prints firmware warnings
  that are normal on Arch. Only mention them if the build actually fails.

Reference implementation (as the user, never under sudo):
```
omarchy-plymouth-set-by-theme mega-dev
```

## Rollback

Each component reverts independently:
- Icons: restore `icons.theme` to `Yaru-dark`, re-apply theme, delete the
  copied icon directory.
- Hooks: remove the two hook files, re-apply theme.
- Screensaver: restore the newest backup of `screensaver.txt`.
- SDDM: `sudo rm /etc/sddm.conf.d/zz-mega-dev-theme.conf`.
- Plymouth: `omarchy-plymouth-reset` restores the stock boot theme and the
  stock SDDM login screen in one go. Like the set commands, run it as the
  user, never under sudo. Alternatively re-run `omarchy-plymouth-set-by-theme`
  with another theme name.
- Base theme: `omarchy theme set <other-theme>` and remove the mega-dev
  directory from the themes folder.

## When something does not match this skill

The machine is the truth, not this document. If a path moved, a command
renamed, or omarchy changed shape, investigate how the current system does
the equivalent thing, achieve the goal state that way, and tell the user
plainly what differed from the skill.
