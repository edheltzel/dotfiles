# Theme Switcher

Unified theme switching system for all applications in dotfiles.

> Inspired by [linkarzu's](https://github.com/linkarzu) theme switching approach.

## Supported Themes

- `eldritch` - Eldritch
- `eldritch-dusk` - Eldritch Dusk (official light). ANSI slots follow upstream's Dusk alacritty port; accents used as text are darkened per hue (normal ≥4.5:1, bright ≥3:1 on `#f0f3f4`) because the official neons are decorative-only on light surfaces (SPEC.md). `color0` is ink, not background. bat and btop start from the upstream Dusk ports with only text foregrounds darkened (graphs, meters, borders keep the neons); re-diff against upstream before syncing.
- `tokyonight` - Tokyo Night
- `rose-pine` - Rosé Pine
- `rose-pine-dawn` - Rosé Pine Dawn (light theme)
- `rose-pine-moon` - Rosé Pine Moon (default)
- `vesper` - Vesper
- `catppuccin-latte` - Catppuccin Latte (light theme)
- `catppuccin-frappe` - Catppuccin Frappé
- `catppuccin-macchiato` - Catppuccin Macchiato
- `catppuccin-mocha` - Catppuccin Mocha
- `dracula` - Dracula
- `gruvbox` - Gruvbox Dark
- `proxysoul` - ProxySoul (deep purple with hot pink accents). Terminal palette is proxySoul's own kitty theme (`kitty/themes/proxysoul-main.conf`, the match for Empryo's `proxysoul-main`); every other app is derived from it. Neovim is local (`nvim/colors/proxysoul.lua`) on top of `eldritch.nvim`, like Eldritch Dusk. bat/yazi syntax and btop/yazi/superfile/pi are hue-for-hue recolors of the Eldritch ports. No omp theme; herdr follows the terminal.

## Supported Applications

| Application  | Eldritch | Tokyo Night | Rose Pine | Rose Pine Dawn | Rose Pine Moon | Vesper | Catppuccin† | Dracula | Gruvbox | ProxySoul |
| ------------ | -------- | ----------- | --------- | -------------- | -------------- | ------ | ----------- | ------- | ------- | --------- |
| Ghostty      | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| Kitty        | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| WezTerm      | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| Neovim       | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| bat          | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| btop         | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| lazygit      | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| Claude Code  | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| herdr‡       | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| herdr-app‡‡  | ✓        |             |           |                |                |        |             | ✓       |         | ✓         |
| Rex††        | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| Empryo‡‡‡    | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| gh-dash§     | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| starship     | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| Superfile¶   | ✓        |             |           |                |                |        | latte       | ✓       |         | ✓         |
| tuxedo**     | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| Yazi∥        | ✓        | ✓           | ✓         | ✓              | ✓              | ✓      | ✓           | ✓       | ✓       | ✓         |
| mdterm#      | dark     | dark        | dark      | light          | dark           | dark   | latte light | dark    | dark    | dark      |

† All four Catppuccin flavors (Latte, Frappé, Macchiato, Mocha) are supported identically. Terminals (Ghostty, WezTerm) and bat use built-in Catppuccin themes; Neovim uses the `catppuccin/nvim` plugin; Kitty and btop use the official port theme files; lazygit uses generated palettes from the official Catppuccin color spec.

‡ herdr switches `name` under `[theme]` in `herdr/config.toml` and reloads the running server live — themes without a herdr built-in (Eldritch, Rose Pine Moon, Catppuccin Frappé/Macchiato) use herdr's `terminal` theme, which follows the host terminal palette this switcher just set.

‡‡ herdr-app uses `herdr-app/themes/<name>.json` when that file exists and skips every other theme. It writes `theme` and the matching light/dark `appearance` in `settings.json` and applies `app.theme` to a running window. Eldritch Dusk is its light theme.

†† Rex imports `rex/<theme>` (a Ghostty theme file; the non-custom ones are generated from the matching kitty theme) with `rex do client.theme.import`. Rex puts it in the light or dark slot that matches the file and reuses the theme on re-import; the switcher then sets the matching appearance mode. Rex.app must be open with Remote Control on, otherwise Rex is skipped. The switcher prefers `rex` on PATH and falls back to the CLI bundled in `/Applications/Rex.app`.

‡‡‡ Empryo writes the same id to `theme.name` (TUI, hot-reloads) and `appearance.themeId` (desktop) in `~/.empryo/config.json`, and drops the cached `appearance.themeTokens` so the desktop rebuilds them. Built-in ids are used except `tokyonight` → `tokyo-night`, `gruvbox` → `gruvbox-dark-medium`, `proxysoul` → `proxysoul-main`; Eldritch and Eldritch Dusk are custom themes copied from `empryo/<name>.json` into `~/.empryo/themes/`. A running desktop window may need a restart to pick up the change.

§ gh-dash (`gh dash`) has no external theme-file support — colors are an inline `theme.colors` key-value block in `gh-dash/config.yml`. Like lazygit, the switcher keeps a per-theme snippet in `gh-dash/[theme].yml` and injects it, replacing only `theme.colors` and leaving `theme.ui` and every other config section untouched. gh-dash validates strictly, so each snippet carries the full color set. Palettes are derived from the matching Kitty theme for cross-app consistency.
Starship follows `palette =` in `starship.toml` for every switcher theme, including `eldritch-dusk`. Neovim's `eldritch-dusk` is local (`nvim/colors/eldritch-dusk.lua`): it registers a Dusk palette with `eldritch.nvim`, which ships none.
¶ Superfile uses local files in `superfile/theme/<name>.toml`; missing file → skipped. New theme files need `just stow config` to link into `~/.config/superfile/theme/`.
\*\* tuxedo loads custom themes from `tuxedo/themes/<theme>.toml` (stowed into `~/.config/tuxedo/themes/`). The switcher writes the file's `name` to `theme =` in the app-owned `~/.config/tuxedo/config.toml`, which tuxedo hot-reloads. Catppuccin files are upstream `docs/themes/`; the rest use the matching gh-dash/kitty palette.
∥ Yazi sets both `dark` and `light` in `yazi/theme.toml` to the same flavor, so the pick wins regardless of terminal luminance. `tokyonight` maps to `tokyo-night`. Gruvbox is the upstream dark port, stored as `gruvbox`. Eldritch Dusk is a local recolor of the Eldritch flavor from the kitty/ghostty palette.
\# mdterm only has `dark`/`light`. The switcher writes `theme` in `mdterm/config.toml`: `light` for Eldritch Dusk, Rosé Pine Dawn, and Catppuccin Latte; `dark` otherwise. The yazi markdown previewer reads that config (no `-T` flag).

## Usage

```bash
# Interactive picker with preview (shows current theme with )
theme

# Direct switch to a specific theme
theme rose-pine-moon

# Show current theme
theme --current

# List available themes (shows current theme with )
theme --list

# Show help
theme --help
```

The interactive picker and `--list` command both show the currently active theme with .

## Files

```
theme-switcher/
├── current                    # Contains current theme name
├── theme-switcher.sh            # Main theme switching script
├── theme-preview.sh                 # Color preview for fzf
├── lazygit/                   # lazygit theme snippets
│   ├── eldritch.yml
│   ├── tokyonight.yml
│   ├── rose-pine.yml
│   ├── rose-pine-dawn.yml
│   ├── rose-pine-moon.yml
│   ├── vesper.yml
│   ├── catppuccin-latte.yml
│   ├── catppuccin-frappe.yml
│   ├── catppuccin-macchiato.yml
│   ├── catppuccin-mocha.yml
│   ├── dracula.yml
│   ├── gruvbox.yml
│   └── proxysoul.yml
├── gh-dash/                   # gh-dash inline-color snippets (theme.colors block)
│   ├── eldritch.yml
│   ├── tokyonight.yml
│   ├── rose-pine.yml
│   ├── rose-pine-dawn.yml
│   ├── rose-pine-moon.yml
│   ├── vesper.yml
│   ├── catppuccin-latte.yml
│   ├── catppuccin-frappe.yml
│   ├── catppuccin-macchiato.yml
│   ├── catppuccin-mocha.yml
│   ├── dracula.yml
│   ├── gruvbox.yml
│   └── proxysoul.yml
└── README.md                  # This file
```

## How It Works

1. **Theme Selection**: The `theme` command (Fish function) calls `theme-switch.sh`
2. **Config Updates**: Script uses `sed` to update each app's config file
3. **Skipped Apps**: Apps without theme support for the selected theme are skipped with a warning
4. **Current Theme**: The selected theme is saved to `current` for reference
5. **Auto Reload**: Ghostty config is automatically reloaded if the app is running

## Reloading Apps

After switching themes:

- **Ghostty**: Automatically reloaded by the theme switcher (triggers `Cmd+Ctrl+Alt+,`)
- **Kitty**: Automatically reloads on config change
- **WezTerm**: Automatically reloads on config change
- **Neovim**: Restart or `:e` to reload
- **bat/btop/lazygit**: Changes apply on next launch
- **starship**: Next prompt
- **Claude Code**: Running sessions update live (via `~/.claude/themes/theme-switcher.json`)
- **gh-dash**: Reads config only at launch — quit and relaunch `gh dash` to apply
- **Superfile**: Applies on next `spf` launch
- **Yazi**: Applies on next `yazi` launch

## Adding New Themes

To add a new theme:

1. Add theme name to `THEMES` array in `theme-switch.sh`
2. Add mapping functions for each app (e.g., `get_ghostty_theme()`)
3. Add `[palettes."<name>"]` with green/red/cyan/pink/purple/yellow/orange/comment/foreground in `starship.toml`
4. Create lazygit theme snippet in `lazygit/[theme-name].yml`
5. Create gh-dash color snippet in `gh-dash/[theme-name].yml` (full `theme.colors` block)
6. Ensure theme files exist for apps that need them

## Troubleshooting

**Theme doesn't apply:**

- Check that the theme file exists for that app
- Verify the config file path in `theme-switch.sh`
- Check for sed errors in terminal output

**Interactive picker not working:**

- Ensure `fzf` is installed: `brew install fzf`
- Make sure scripts are executable: `chmod +x theme-switch.sh preview.sh`

**Colors look wrong:**

- Verify terminal supports true color (24-bit)
- Check terminal's color profile settings
- Ensure theme files are properly formatted
