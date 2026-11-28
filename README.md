# Mega Dev

An unofficial Omarchy theme inspired by the visual language of
[mega.dev](https://mega.dev/): black fields, halftone dither, pixel typography,
red print-registration marks, and sparse blue/yellow signal accents.

This is a fan-made theme. It is not affiliated with or endorsed by mega.dev.

![Mega Dev preview](preview.png)

## Install

```bash
omarchy theme install https://github.com/RafalWojciechRolsky/omarchy-mega-dev-theme
```

The install command applies the theme. If you only need to re-apply it later:

```bash
omarchy theme set mega-dev
```

Cycle the bundled wallpapers with:

```bash
omarchy theme bg next
```

### Full installation, two ways

The base theme is only part of the experience. Icons, corner/GTK hooks,
screensaver branding, the SDDM login theme, and the Plymouth boot screen are
optional extras that Omarchy does not install automatically.

**With an agent** - point your agent at this repository and ask it to install
the theme. `SKILL.md` describes the installation declaratively: goal states
to reach, verification per step, traps to avoid, and where it must ask you
first. Machines differ, and the skill tells the agent how to adapt instead
of replaying commands blindly.

**By hand** - clone this repository and run:

```bash
./install.sh
```

The script covers the standard case: installs everything user-level, then
asks before each sudo-requiring extra. Every replaced file is backed up with
a timestamp. See `extras/README.md` for manual steps and rollback.

## What the base theme includes

- `colors.toml` with the black/red/blue/yellow palette
- three static 1920x1200 wallpapers in `backgrounds/`
- Omarchy shell overrides for the bar, launcher, menu, notifications,
  lock screen, polkit, controls, and image picker
- `btop.theme`, `chromium.theme`, and `keyboard.rgb`
- stock `Yaru-dark` icons as a safe default

The theme is intentionally static: no video wallpapers, no intro videos, and no
background hooks in the base install.

## Optional extras

The original desktop setup also uses three pieces that Omarchy cannot install
automatically from a theme repository:

- `Mega-Dev-Dark` icons, a dark charcoal/crimson derivative of Yaru
- a hook that enables sharp window corners while Mega Dev is active
- a hook that applies black GTK window colors while Mega Dev is active

They are included in `extras/` for people who want the full effect. See
[`extras/README.md`](extras/README.md) before installing them.

## Notes for theme installers

Omarchy filters files that can execute code when a theme is installed from a
repository. In particular, a shipped `hyprland.lua` is not staged. For that
reason this repository does not depend on custom Lua. Sharp corners are an
optional hook instead.

## License

GPL-3.0. The optional `Mega-Dev-Dark` icon set contains modified icons derived
from the GPL-3.0-licensed Yaru icon theme, so the repository is kept under
GPL-3.0 for simplicity. Yaru remains Copyright its authors.
