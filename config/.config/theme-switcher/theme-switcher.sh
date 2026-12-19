#!/usr/bin/env bash
# Theme switcher for dotfiles
# Switches themes across multiple applications

set -e

THEMES_DIR="$HOME/.config/theme-switcher"
DOTFILES="$HOME/.dotfiles"
CONFIG="$DOTFILES/config/.config"
# Available themes
THEMES=("eldritch" "eldritch-dusk" "tokyonight" "rose-pine" "rose-pine-dawn" "rose-pine-moon" "vesper" "catppuccin-latte" "catppuccin-frappe" "catppuccin-macchiato" "catppuccin-mocha" "dracula" "gruvbox" "proxysoul")

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Tracking arrays for the post-run summary
UPDATED_APPS=()
SKIPPED_APPS=()
MISSING_APPS=()

#------------------------------------------------------------------------------
# Helper Functions
#------------------------------------------------------------------------------

info() {
  echo -e "${BLUE}INFO:${NC} $1"
}

success() {
  echo -e "${GREEN}✓${NC} $1"
}

warning() {
  echo -e "${YELLOW}WARNING:${NC} $1"
}

error() {
  echo -e "${RED}ERROR:${NC} $1" >&2
  exit 1
}

# Detect install via CLI binary on PATH or macOS app bundle in /Applications
is_installed() {
  local cmd="$1"
  local app_bundle="${2:-}"
  if command -v "$cmd" &>/dev/null; then
    return 0
  fi
  if [[ -n "$app_bundle" && -d "$app_bundle" ]]; then
    return 0
  fi
  return 1
}

#------------------------------------------------------------------------------
# Theme Name Mappings
#------------------------------------------------------------------------------

get_ghostty_theme() {
  case "$1" in
  eldritch) echo "config-file" ;;
  eldritch-dusk) echo "config-file" ;;
  tokyonight) echo "TokyoNight Night" ;;
  rose-pine) echo "Rose Pine" ;;
  rose-pine-dawn) echo "Rose Pine Dawn" ;;
  rose-pine-moon) echo "Rose Pine Moon" ;;
  vesper) echo "Vesper" ;;
  catppuccin-latte) echo "Catppuccin Latte" ;;
  catppuccin-frappe) echo "Catppuccin Frappe" ;;
  catppuccin-macchiato) echo "Catppuccin Macchiato" ;;
  catppuccin-mocha) echo "Catppuccin Mocha" ;;
  dracula) echo "Dracula" ;;
  gruvbox) echo "Gruvbox Dark" ;;
  esac
}

get_kitty_theme() {
  case "$1" in
  eldritch) echo "eldritch-neoed.conf" ;;
  eldritch-dusk) echo "eldritch-dusk.conf" ;;
  tokyonight) echo "tokyonight.conf" ;;
  rose-pine) echo "rose-pine.conf" ;;
  rose-pine-dawn) echo "rose-pine-dawn.conf" ;;
  rose-pine-moon) echo "rose-pine-moon.conf" ;;
  vesper) echo "vesper.conf" ;;
  catppuccin-latte) echo "catppuccin-latte.conf" ;;
  catppuccin-frappe) echo "catppuccin-frappe.conf" ;;
  catppuccin-macchiato) echo "catppuccin-macchiato.conf" ;;
  catppuccin-mocha) echo "catppuccin-mocha.conf" ;;
  dracula) echo "dracula.conf" ;;
  gruvbox) echo "gruvbox.conf" ;;
  proxysoul) echo "proxysoul-main.conf" ;;
  esac
}

get_wezterm_theme() {
  case "$1" in
  eldritch) echo "Eldritch" ;;
  eldritch-dusk) echo "Eldritch Dusk" ;;
  tokyonight) echo "Tokyo Night" ;;
  rose-pine) echo "rose-pine" ;;
  rose-pine-dawn) echo "rose-pine-dawn" ;;
  rose-pine-moon) echo "rose-pine-moon" ;;
  vesper) echo "vesper" ;;
  catppuccin-latte) echo "Catppuccin Latte" ;;
  catppuccin-frappe) echo "Catppuccin Frappe" ;;
  catppuccin-macchiato) echo "Catppuccin Macchiato" ;;
  catppuccin-mocha) echo "Catppuccin Mocha" ;;
  dracula) echo "Dracula (Official)" ;;
  gruvbox) echo "Gruvbox Dark (Gogh)" ;;
  proxysoul) echo "ProxySoul" ;;
  esac
}

get_neovim_theme() {
  case "$1" in
  eldritch) echo "eldritch" ;;
  eldritch-dusk) echo "eldritch-dusk" ;; # local nvim/colors/eldritch-dusk.lua
  tokyonight) echo "tokyonight" ;;
  rose-pine) echo "rose-pine" ;;
  rose-pine-dawn) echo "rose-pine-dawn" ;;
  rose-pine-moon) echo "rose-pine-moon" ;;
  vesper) echo "vesper" ;;
  catppuccin-latte) echo "catppuccin-latte" ;;
  catppuccin-frappe) echo "catppuccin-frappe" ;;
  catppuccin-macchiato) echo "catppuccin-macchiato" ;;
  catppuccin-mocha) echo "catppuccin-mocha" ;;
  dracula) echo "dracula" ;;
  gruvbox) echo "gruvbox" ;;
  proxysoul) echo "proxysoul" ;; # local nvim/colors/proxysoul.lua
  esac
}

get_bat_theme() {
  case "$1" in
  eldritch) echo "eldritch" ;;
  eldritch-dusk) echo "eldritch-dusk" ;;
  tokyonight) echo "tokyonight_night" ;; # bat builtin
  rose-pine) echo "rose-pine" ;;
  rose-pine-dawn) echo "rose-pine-dawn" ;;
  rose-pine-moon) echo "rose-pine-moon" ;;
  vesper) echo "vesper" ;; # Custom tmTheme
  catppuccin-latte) echo "Catppuccin Latte" ;;       # bat builtin
  catppuccin-frappe) echo "Catppuccin Frappe" ;;     # bat builtin
  catppuccin-macchiato) echo "Catppuccin Macchiato" ;; # bat builtin
  catppuccin-mocha) echo "Catppuccin Mocha" ;;       # bat builtin
  dracula) echo "Dracula" ;;                         # bat builtin
  gruvbox) echo "gruvbox-dark" ;;                    # bat builtin
  proxysoul) echo "proxysoul" ;; # Custom tmTheme
  esac
}

get_btop_theme() {
  case "$1" in
  eldritch) echo "eldritch" ;;
  eldritch-dusk) echo "eldritch-dusk" ;;
  tokyonight) echo "tokyonight" ;;
  rose-pine) echo "rose-pine" ;;
  rose-pine-dawn) echo "rose-pine-dawn" ;;
  rose-pine-moon) echo "rose-pine-moon" ;;
  vesper) echo "vesper" ;;     # Custom theme file
  catppuccin-latte) echo "catppuccin-latte" ;;
  catppuccin-frappe) echo "catppuccin-frappe" ;;
  catppuccin-macchiato) echo "catppuccin-macchiato" ;;
  catppuccin-mocha) echo "catppuccin-mocha" ;;
  dracula) echo "dracula" ;;
  gruvbox) echo "gruvbox" ;;
  proxysoul) echo "proxysoul" ;; # Custom theme file
  esac
}

get_claude_theme() {
  case "$1" in
  eldritch) echo "custom:eldritch" ;;
  eldritch-dusk) echo "custom:eldritch-dusk" ;;
  tokyonight) echo "custom:tokyonight" ;;
  vesper) echo "custom:vesper" ;;
  rose-pine) echo "custom:rose-pine" ;;
  rose-pine-dawn) echo "custom:rose-pine-dawn" ;;
  rose-pine-moon) echo "custom:rose-pine-moon" ;;
  catppuccin-latte) echo "custom:catppuccin-latte" ;;
  catppuccin-frappe) echo "custom:catppuccin-frappe" ;;
  catppuccin-macchiato) echo "custom:catppuccin-macchiato" ;;
  catppuccin-mocha) echo "custom:catppuccin-mocha" ;;
  dracula) echo "custom:dracula" ;;
  gruvbox) echo "custom:gruvbox" ;;
  proxysoul) echo "custom:proxysoul" ;;
  *) echo "" ;; # Skip — no custom theme JSON for this theme
  esac
}

# Herdr theme name. Maps to a herdr built-in when one matches exactly; otherwise
# "terminal" — which follows the host terminal palette this switcher just themed,
# so eldritch / catppuccin-frappe / rose-pine-moon etc. still render faithfully.
get_herdr_theme() {
  case "$1" in
  tokyonight) echo "tokyo-night" ;;
  rose-pine) echo "rose-pine" ;;
  rose-pine-dawn) echo "rose-pine-dawn" ;;
  vesper) echo "vesper" ;;
  catppuccin-latte) echo "catppuccin-latte" ;;
  catppuccin-mocha) echo "catppuccin" ;;
  dracula) echo "dracula" ;;
  gruvbox) echo "gruvbox" ;;
  *) echo "terminal" ;; # Follow the (already-themed) host terminal palette
  esac
}

# Empryo theme id, shared by the TUI (theme.name) and desktop (appearance.themeId).
# Eldritch and Eldritch Dusk are custom themes shipped from empryo/<name>.json.
get_empryo_theme() {
  case "$1" in
  tokyonight) echo "tokyo-night" ;;
  gruvbox) echo "gruvbox-dark-medium" ;;
  proxysoul) echo "proxysoul-main" ;;
  *) echo "$1" ;;
  esac
}

get_superfile_theme() {
  local name="$1"
  if [[ -f "$CONFIG/superfile/theme/${name}.toml" ]]; then
    echo "$name"
  else
    echo ""
  fi
}

# Flavor dir is flavors/<name>.yazi. tokyonight's dir is tokyo-night.
# Missing dir → skip. Do not invent flavors.
get_yazi_theme() {
  local name="$1"
  case "$name" in
  tokyonight) name="tokyo-night" ;;
  esac
  if [[ -d "$CONFIG/yazi/flavors/${name}.yazi" ]]; then
    echo "$name"
  else
    echo ""
  fi
}

# mdterm has no custom themes, only dark/light.
get_mdterm_theme() {
  case "$1" in
  eldritch-dusk | rose-pine-dawn | catppuccin-latte) echo "light" ;;
  *) echo "dark" ;;
  esac
}

get_pi_theme() {
  local name="$1"
  if [[ -f "$THEMES_DIR/pi/${name}.json" ]] || [[ -f "$HOME/.pi/agent/themes/${name}.json" ]]; then
    echo "$name"
  else
    echo ""
  fi
}

get_omp_theme() {
  local mapped=""
  case "$1" in
  eldritch) mapped="eldritch-cthulhu" ;;
  eldritch-dusk) mapped="eldritch-dusk" ;;
  tokyonight) mapped="dark-tokyo-night" ;;
  rose-pine | rose-pine-moon) mapped="dark-rose-pine" ;;
  catppuccin-latte) mapped="light-catppuccin" ;;
  catppuccin-frappe | catppuccin-macchiato | catppuccin-mocha) mapped="dark-catppuccin" ;;
  dracula) mapped="dark-dracula" ;;
  gruvbox) mapped="dark-gruvbox" ;;
  esac
  if [[ -z "$mapped" ]]; then
    echo ""
    return
  fi
  if [[ "$mapped" == eldritch-* && ! -f "$HOME/.omp/agent/themes/${mapped}.json" ]]; then
    echo ""
    return
  fi
  echo "$mapped"
}

#------------------------------------------------------------------------------
# Update Functions
#------------------------------------------------------------------------------

# Collapse a ghostty option to a single active line: rewrite the first line
# matching $key (commented or not) to $repl, drop any other lines for that key,
# and append $repl if the key was absent. Keeps the config idempotent across
# repeated switches (no duplicate/orphaned theme or config-file lines).
set_ghostty_line() {
  local file="$1" key="$2" repl="$3"
  awk -v key="$key" -v repl="$repl" '
    $0 ~ "^[[:space:]]*#?[[:space:]]*" key "[[:space:]]*=" {
      if (!done) { print repl; done = 1 }
      next
    }
    { print }
    END { if (!done) print repl }
  ' "$file" >"$file.tmp" && mv "$file.tmp" "$file"
}

update_ghostty() {
  local theme="$1"

  if ! is_installed ghostty "/Applications/Ghostty.app"; then
    MISSING_APPS+=("Ghostty")
    info "Ghostty → not installed, skipped"
    return
  fi

  local config_file="$CONFIG/ghostty/config"
  local theme_file="$CONFIG/ghostty/themes/$theme"

  if [[ -f "$theme_file" ]]; then
    # Local theme file (themes/<name>) — keeps custom cursor/selection colors
    # the bundled Ghostty themes don't define. Loaded via `config-file`; any
    # active `theme =` line is commented so it doesn't take precedence.
    sed -i '' -E 's|^([[:space:]]*)theme([[:space:]]+)=|\1#theme\2=|' "$config_file"
    set_ghostty_line "$config_file" "config-file" "config-file = \"themes/$theme\""
    UPDATED_APPS+=("Ghostty → $theme (local file)")
    success "Ghostty → $theme (local file)"
  else
    # Bundled Ghostty theme — comment any active `config-file =`, set `theme =`.
    local ghostty_theme=$(get_ghostty_theme "$theme")
    sed -i '' -E 's|^([[:space:]]*)config-file([[:space:]]+)=|\1#config-file\2=|' "$config_file"
    set_ghostty_line "$config_file" "theme" "theme = $ghostty_theme"
    UPDATED_APPS+=("Ghostty → $ghostty_theme")
    success "Ghostty → $ghostty_theme"
  fi
  # App Support loads after XDG and wins. Ghostex pins theme there.
  local override
  for override in \
    "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty" \
    "$HOME/Library/Application Support/com.mitchellh.ghostty/config"; do
    [[ -f "$override" ]] || continue
    sed -i '' -E 's|^([[:space:]]*)theme([[:space:]]+)=|\1#theme\2=|' "$override"
  done
}

update_kitty() {
  local theme="$1"

  if ! is_installed kitty "/Applications/kitty.app"; then
    MISSING_APPS+=("Kitty")
    info "Kitty → not installed, skipped"
    return
  fi

  local kitty_theme=$(get_kitty_theme "$theme")
  local config_file="$CONFIG/kitty/kitty.conf"

  if [[ -z "$kitty_theme" ]]; then
    SKIPPED_APPS+=("Kitty (theme $theme not available)")
    warning "Kitty → skipped (theme not available)"
    return
  fi

  # Update the include line within the BEGIN_KITTY_THEME block
  sed -i '' "s|^include ./themes/.*\.conf|include ./themes/$kitty_theme|" "$config_file"

  UPDATED_APPS+=("Kitty → $kitty_theme")
  success "Kitty → $kitty_theme"
}

update_wezterm() {
  local theme="$1"

  if ! is_installed wezterm "/Applications/WezTerm.app"; then
    MISSING_APPS+=("WezTerm")
    info "WezTerm → not installed, skipped"
    return
  fi

  local wezterm_theme=$(get_wezterm_theme "$theme")
  local config_file="$CONFIG/wezterm/theme.lua"

  sed -i '' "s/^M\.name = .*/M.name = \"$wezterm_theme\"/" "$config_file"
  UPDATED_APPS+=("WezTerm → $wezterm_theme")
  success "WezTerm → $wezterm_theme"
}

update_neovim() {
  local theme="$1"

  if ! is_installed nvim; then
    MISSING_APPS+=("Neovim")
    info "Neovim → not installed, skipped"
    return
  fi

  local nvim_theme=$(get_neovim_theme "$theme")
  if [[ -z "$nvim_theme" ]]; then
    SKIPPED_APPS+=("Neovim (no colorscheme for $theme)")
    warning "Neovim → skipped (no colorscheme for $theme)"
    return
  fi

  local config_file="$DOTFILES/config/.config/nvim/lua/plugins/ui/colorscheme.lua"

  sed -i '' "s/colorscheme = \".*\"/colorscheme = \"$nvim_theme\"/" "$config_file"
  UPDATED_APPS+=("Neovim → $nvim_theme")
  success "Neovim → $nvim_theme"
}

update_bat() {
  local theme="$1"

  if ! is_installed bat; then
    MISSING_APPS+=("bat")
    info "bat → not installed, skipped"
    return
  fi

  local bat_theme=$(get_bat_theme "$theme")
  local config_file="$CONFIG/bat/config"

  if [[ -z "$bat_theme" ]]; then
    SKIPPED_APPS+=("bat (theme $theme not available)")
    warning "bat → skipped (theme not available)"
    return
  fi

  sed -i '' "s/--theme=\".*\"/--theme=\"$bat_theme\"/" "$config_file"
  UPDATED_APPS+=("bat → $bat_theme")
  success "bat → $bat_theme"
}

update_btop() {
  local theme="$1"

  if ! is_installed btop; then
    MISSING_APPS+=("btop")
    info "btop → not installed, skipped"
    return
  fi

  local btop_theme=$(get_btop_theme "$theme")
  local config_file="$CONFIG/btop/btop.conf"

  if [[ -z "$btop_theme" ]]; then
    SKIPPED_APPS+=("btop (theme $theme not available)")
    warning "btop → skipped (theme not available)"
    return
  fi

  sed -i '' "s/color_theme = \".*\"/color_theme = \"$btop_theme\"/" "$config_file"

  UPDATED_APPS+=("btop → $btop_theme")
  success "btop → $btop_theme"
}

update_starship() {
  local theme="$1"

  if ! is_installed starship; then
    MISSING_APPS+=("starship")
    info "starship → not installed, skipped"
    return
  fi

  local config_file="$CONFIG/starship.toml"
  if ! grep -q '^palette = ' "$config_file"; then
    SKIPPED_APPS+=("starship (no palette = line)")
    warning "starship → skipped (no palette = line)"
    return
  fi

  sed -i '' "s/^palette = .*/palette = \"$theme\"/" "$config_file"
  UPDATED_APPS+=("starship → $theme palette")
  success "starship → $theme palette"
}

update_lazygit() {
  local theme="$1"

  if ! is_installed lazygit; then
    MISSING_APPS+=("lazygit")
    info "lazygit → not installed, skipped"
    return
  fi

  local config_file="$CONFIG/lazygit/config.yml"
  local theme_file="$THEMES_DIR/lazygit/${theme}.yml"

  if [[ ! -f "$theme_file" ]]; then
    SKIPPED_APPS+=("lazygit (theme snippet $theme.yml not found)")
    warning "lazygit → skipped (theme snippet not found)"
    return
  fi

  # Find the start and end of the gui.theme block
  # Use awk to replace the entire gui.theme block
  awk -v theme_file="$theme_file" '
    /^gui:/ { in_gui=1; print; next }
    in_gui && /^  theme:/ {
      in_theme=1
      while ((getline line < theme_file) > 0) {
        print line
      }
      close(theme_file)
      next
    }
    in_theme && /^  [a-z]/ { in_theme=0; in_gui=0 }
    in_theme { next }
    { print }
  ' "$config_file" >"$config_file.tmp" && mv "$config_file.tmp" "$config_file"

  UPDATED_APPS+=("lazygit → $theme")
  success "lazygit → $theme"
}

update_claude() {
  local theme="$1"

  if ! is_installed claude; then
    MISSING_APPS+=("claude")
    info "claude → not installed, skipped"
    return
  fi

  local claude_theme=$(get_claude_theme "$theme")
  local config_file="$HOME/.claude/settings.json"
  local themes_dir="$HOME/.claude/themes"

  if [[ -z "$claude_theme" || ! -f "$THEMES_DIR/claude/${claude_theme#custom:}.json" ]]; then
    SKIPPED_APPS+=("claude (no theme JSON for $theme)")
    warning "claude → skipped (no theme JSON for $theme)"
    return
  fi

  if ! grep -q '"theme": "' "$config_file" 2>/dev/null; then
    SKIPPED_APPS+=("claude (no \"theme\" key in settings.json)")
    warning "claude → skipped (add \"theme\": \"custom:theme-switcher\" to settings.json)"
    return
  fi

  # Running sessions never re-read `theme` from settings.json, but they do
  # reload a changed file in ~/.claude/themes/. So settings point at one stable
  # slug and each switch rewrites that file in place.
  mkdir -p "$themes_dir"
  cp "$THEMES_DIR/claude/${claude_theme#custom:}.json" "$themes_dir/theme-switcher.json"

  if ! grep -q '"theme": "custom:theme-switcher"' "$config_file"; then
    # Resolve symlinks — BSD sed -i refuses to edit through them
    local real_path
    if [[ -L "$config_file" ]]; then
      real_path=$(readlink "$config_file")
      [[ "$real_path" != /* ]] && real_path="$(cd "$(dirname "$config_file")" && cd "$(dirname "$real_path")" && pwd)/$(basename "$real_path")"
    else
      real_path="$config_file"
    fi
    sed -i '' 's|"theme": "[^"]*"|"theme": "custom:theme-switcher"|' "$real_path"
  fi

  UPDATED_APPS+=("claude → $claude_theme")
  success "claude → $claude_theme"
}

update_herdr() {
  local theme="$1"

  if ! is_installed herdr; then
    MISSING_APPS+=("herdr")
    info "herdr → not installed, skipped"
    return
  fi

  local herdr_theme=$(get_herdr_theme "$theme")
  local config_file="$CONFIG/herdr/config.toml"

  # Replace the name = line within the [theme] section only (block-scoped, so the
  # many other name-like keys in config.toml are never touched).
  awk -v repl="name = \"$herdr_theme\"" '
    /^\[theme\]/ { print; in_theme=1; next }
    in_theme && /^\[/ { in_theme=0 }
    in_theme && /^[[:space:]]*name[[:space:]]*=/ { print repl; next }
    { print }
  ' "$config_file" >"$config_file.tmp" && mv "$config_file.tmp" "$config_file"

  # Apply live to the running server, if any (no restart needed)
  herdr server reload-config &>/dev/null || true

  UPDATED_APPS+=("herdr → $herdr_theme")
  success "herdr → $herdr_theme"
}

# herdr-app reads themes/<name>.json. A theme without one is skipped. The
# settings.json theme is the default, but a saved theme-picker choice overrides
# it, so a running window also gets app.theme.
update_herdr_app() {
  local theme="$1"

  if ! is_installed herdr-app "/Applications/Herdr.app"; then
    MISSING_APPS+=("herdr-app")
    info "herdr-app → not installed, skipped"
    return
  fi

  if [[ ! -f "$CONFIG/herdr-app/themes/$theme.json" ]]; then
    SKIPPED_APPS+=("herdr-app (no themes/$theme.json)")
    info "herdr-app → no $theme theme, skipped"
    return
  fi

  local settings="$CONFIG/herdr-app/settings.json"
  local tmp appearance
  command -v jq &>/dev/null || error "herdr-app requires jq"
  appearance=$(get_mdterm_theme "$theme")
  tmp=$(mktemp "$settings.XXXXXX")
  jq --arg theme "$theme" --arg appearance "$appearance" '.theme = $theme | .appearance = $appearance' "$settings" >"$tmp"
  mv "$tmp" "$settings"
  touch -h "${XDG_CONFIG_HOME:-$HOME/.config}/herdr-app/settings.json"

  if herdr-app status &>/dev/null; then
    herdr-app do app.theme --name "$theme" &>/dev/null || true
  fi

  UPDATED_APPS+=("herdr-app → $theme")
  success "herdr-app → $theme"
}

# Rex imports a Ghostty theme file and selects it in the light or dark slot that
# matches the file; re-importing a name reuses the existing custom theme. The
# appearance switch makes that slot visible. Needs Rex.app open with Remote Control.
update_rex() {
  local theme="$1"
  local PATH="$PATH:/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS"

  if ! is_installed rex; then
    MISSING_APPS+=("rex")
    info "rex → not installed, skipped"
    return
  fi

  local theme_file="$THEMES_DIR/rex/$theme"
  if [[ ! -f "$theme_file" ]]; then
    SKIPPED_APPS+=("rex (no rex/$theme)")
    info "rex → no $theme theme, skipped"
    return
  fi

  if ! rex "do" client.theme.import path="$theme_file" &>/dev/null; then
    SKIPPED_APPS+=("rex (app not running or Remote Control off)")
    warning "rex → skipped (app not running or Remote Control off)"
    return
  fi
  if ! rex "do" client.appearance.switch_mode mode="$(get_mdterm_theme "$theme")" &>/dev/null; then
    SKIPPED_APPS+=("rex (appearance switch failed)")
    warning "rex → imported $theme but could not switch appearance"
    return
  fi

  UPDATED_APPS+=("rex → $theme")
  success "rex → $theme"
}

# Empryo hot-reloads config.json. Dropping the cached appearance.themeTokens makes
# the desktop app rebuild them from the new themeId.
update_empryo() {
  local theme="$1"
  local config_file="$HOME/.empryo/config.json"

  if [[ ! -f "$config_file" ]]; then
    MISSING_APPS+=("empryo")
    info "empryo → not installed, skipped"
    return
  fi
  command -v jq &>/dev/null || error "empryo requires jq"

  local empryo_theme tmp
  empryo_theme=$(get_empryo_theme "$theme")
  if [[ -f "$THEMES_DIR/empryo/$empryo_theme.json" ]]; then
    mkdir -p "$HOME/.empryo/themes"
    cp "$THEMES_DIR/empryo/$empryo_theme.json" "$HOME/.empryo/themes/$empryo_theme.json"
  fi

  tmp=$(mktemp "$config_file.XXXXXX")
  if ! jq --arg t "$empryo_theme" '.theme.name = $t | .appearance.themeId = $t | del(.appearance.themeTokens)' "$config_file" >"$tmp"; then
    rm -f "$tmp"
    SKIPPED_APPS+=("empryo (could not update config.json)")
    warning "empryo → skipped (could not update config.json)"
    return
  fi
  mv "$tmp" "$config_file"

  UPDATED_APPS+=("empryo → $empryo_theme")
  success "empryo → $empryo_theme"
}

update_ghdash() {
  local theme="$1"

  # gh-dash is a `gh` extension (`gh dash`), not a bare binary on PATH — detect the
  # installed extension binary (XDG data dir), falling back to a bare gh-dash on PATH.
  local gh_dash_bin="${XDG_DATA_HOME:-$HOME/.local/share}/gh/extensions/gh-dash/gh-dash"
  if [[ ! -x "$gh_dash_bin" ]] && ! command -v gh-dash &>/dev/null; then
    MISSING_APPS+=("gh-dash")
    info "gh-dash → not installed, skipped"
    return
  fi

  local config_file="$CONFIG/gh-dash/config.yml"
  local theme_file="$THEMES_DIR/gh-dash/${theme}.yml"

  if [[ ! -f "$theme_file" ]]; then
    SKIPPED_APPS+=("gh-dash (theme snippet $theme.yml not found)")
    warning "gh-dash → skipped (theme snippet not found)"
    return
  fi

  # gh-dash theming is inline key-value under theme.colors (no external theme-file
  # reference), so swap the whole colors block from the snippet. Block-scoped to
  # theme.colors: the awk stops at the next 2-space key (theme.ui), leaving ui — and
  # every other config section — untouched. gh-dash rejects a partial palette, so the
  # snippet always carries the complete key set.
  awk -v theme_file="$theme_file" '
    /^theme:/ { in_theme=1; print; next }
    in_theme && /^  colors:/ {
      in_colors=1
      while ((getline line < theme_file) > 0) {
        print line
      }
      close(theme_file)
      next
    }
    in_colors && /^  [a-z]/ { in_colors=0; in_theme=0 }
    in_colors { next }
    { print }
  ' "$config_file" >"$config_file.tmp" && mv "$config_file.tmp" "$config_file"

  UPDATED_APPS+=("gh-dash → $theme")
  success "gh-dash → $theme"
}

update_superfile() {
  local theme="$1"

  if ! is_installed spf && ! is_installed superfile; then
    MISSING_APPS+=("superfile")
    info "superfile → not installed, skipped"
    return
  fi

  local spf_theme=$(get_superfile_theme "$theme")

  if [[ -z "$spf_theme" ]]; then
    SKIPPED_APPS+=("superfile (theme $theme not available)")
    warning "superfile → skipped (theme not available)"
    return
  fi

  sed -i '' "s/^theme = \".*\"/theme = \"$spf_theme\"/" "$CONFIG/superfile/config.toml"

  UPDATED_APPS+=("superfile → $spf_theme")
  success "superfile → $spf_theme"
}

update_tuxedo() {
  local theme="$1"

  if ! is_installed tuxedo; then
    MISSING_APPS+=("tuxedo")
    info "tuxedo → not installed, skipped"
    return
  fi

  local theme_file="$CONFIG/tuxedo/themes/${theme}.toml"
  if [[ ! -f "$theme_file" ]]; then
    SKIPPED_APPS+=("tuxedo (theme $theme not available)")
    warning "tuxedo → skipped (theme not available)"
    return
  fi

  # tuxedo selects by the theme file's `name`; config.toml is app-owned (untracked)
  # and hot-reloads, so running instances pick this up live.
  local name config_file="$HOME/.config/tuxedo/config.toml"
  name=$(sed -n 's/^name = //p' "$theme_file")
  mkdir -p "${config_file%/*}"
  touch "$config_file"
  if grep -q '^theme = ' "$config_file"; then
    sed -i '' "s/^theme = .*/theme = $name/" "$config_file"
  else
    echo "theme = $name" >>"$config_file"
  fi

  UPDATED_APPS+=("tuxedo → $name")
  success "tuxedo → $name"
}

update_yazi() {
  local theme="$1"

  if ! is_installed yazi; then
    MISSING_APPS+=("yazi")
    info "yazi → not installed, skipped"
    return
  fi

  local yazi_theme
  yazi_theme=$(get_yazi_theme "$theme")
  local config_file="$CONFIG/yazi/theme.toml"

  if [[ -z "$yazi_theme" || ! -f "$config_file" ]]; then
    SKIPPED_APPS+=("yazi (theme $theme not available)")
    warning "yazi → skipped (theme not available)"
    return
  fi

  # Both slots: yazi picks dark/light from terminal luminance, so one slot would no-op.
  awk -v theme="$yazi_theme" '
    /^dark[[:space:]]*=/ { print "dark = \"" theme "\""; seen_dark = 1; next }
    /^light[[:space:]]*=/ { print "light = \"" theme "\""; seen_light = 1; next }
    { print }
    END {
      if (!seen_dark) print "dark = \"" theme "\""
      if (!seen_light) print "light = \"" theme "\""
    }
  ' "$config_file" >"$config_file.tmp" && mv "$config_file.tmp" "$config_file"
  UPDATED_APPS+=("yazi → $yazi_theme")
  success "yazi → $yazi_theme"
}

update_mdterm() {
  local theme="$1"

  if ! is_installed mdterm; then
    MISSING_APPS+=("mdterm")
    info "mdterm → not installed, skipped"
    return
  fi

  local mdterm_theme
  mdterm_theme=$(get_mdterm_theme "$theme")
  sed -i '' -E "s/^theme = \"[a-z]+\"/theme = \"$mdterm_theme\"/" "$CONFIG/mdterm/config.toml"
  UPDATED_APPS+=("mdterm → $mdterm_theme")
  success "mdterm → $mdterm_theme"
}

update_pi() {
  local theme="$1"

  if ! is_installed pi; then
    MISSING_APPS+=("pi")
    info "pi → not installed, skipped"
    return
  fi

  local pi_theme
  pi_theme=$(get_pi_theme "$theme")
  local config_file="$HOME/.pi/agent/settings.json"

  if [[ -z "$pi_theme" ]]; then
    SKIPPED_APPS+=("pi (theme $theme not available)")
    warning "pi → skipped (theme not available)"
    return
  fi

  if [[ ! -e "$config_file" ]]; then
    SKIPPED_APPS+=("pi (settings.json not found)")
    warning "pi → skipped (settings.json not found)"
    return
  fi

  mkdir -p "$HOME/.pi/agent/themes"
  if [[ -f "$THEMES_DIR/pi/${pi_theme}.json" ]]; then
    cp "$THEMES_DIR/pi/${pi_theme}.json" "$HOME/.pi/agent/themes/${pi_theme}.json"
  fi

  local real_path
  if [[ -L "$config_file" ]]; then
    real_path=$(readlink "$config_file")
    [[ "$real_path" != /* ]] && real_path="$(cd "$(dirname "$config_file")" && cd "$(dirname "$real_path")" && pwd)/$(basename "$real_path")"
  else
    real_path="$config_file"
  fi

  if ! command -v python3 &>/dev/null; then
    SKIPPED_APPS+=("pi (python3 not found)")
    warning "pi → skipped (python3 not found)"
    return
  fi

  if ! python3 -c '
import json, pathlib, sys
path = pathlib.Path(sys.argv[1])
theme = sys.argv[2]
data = json.loads(path.read_text())
if not isinstance(data, dict):
    raise SystemExit("settings.json is not an object")
data["theme"] = theme
path.write_text(json.dumps(data, indent=2) + "\n")
' "$real_path" "$pi_theme" 2>/dev/null; then
    SKIPPED_APPS+=("pi (could not update settings.json)")
    warning "pi → skipped (could not update settings.json)"
    return
  fi
  UPDATED_APPS+=("pi → $pi_theme")
  success "pi → $pi_theme"
}

update_omp() {
  local theme="$1"

  if ! is_installed omp; then
    MISSING_APPS+=("omp")
    info "omp → not installed, skipped"
    return
  fi

  local omp_theme
  omp_theme=$(get_omp_theme "$theme")
  if [[ -z "$omp_theme" ]]; then
    SKIPPED_APPS+=("omp (theme $theme not available)")
    warning "omp → skipped (theme not available)"
    return
  fi

  # Both slots: omp picks dark/light from terminal luminance, so one slot would no-op.
  omp config set theme.dark "$omp_theme"
  omp config set theme.light "$omp_theme"
  UPDATED_APPS+=("omp → $omp_theme")
  success "omp → $omp_theme"
}

reload_ghostty() {
  # Ghostty requires manual reload - show message if running
  if ps aux | grep -q "[g]hostty"; then
    echo ""
    info "Ghostty: Press Shift+Ctrl+Alt+, to reload config"
  fi
}

print_summary() {
  echo ""
  echo "════════════════════════════════════════"
  echo " Theme Switch Summary"
  echo "════════════════════════════════════════"

  if [[ ${#UPDATED_APPS[@]} -gt 0 ]]; then
    echo ""
    echo -e "${GREEN}Updated (${#UPDATED_APPS[@]}):${NC}"
    for app in "${UPDATED_APPS[@]}"; do
      echo -e "  ${GREEN}✓${NC} $app"
    done
  fi

  if [[ ${#SKIPPED_APPS[@]} -gt 0 ]]; then
    echo ""
    echo -e "${YELLOW}Skipped — theme unavailable (${#SKIPPED_APPS[@]}):${NC}"
    for app in "${SKIPPED_APPS[@]}"; do
      echo -e "  ${YELLOW}-${NC} $app"
    done
  fi

  if [[ ${#MISSING_APPS[@]} -gt 0 ]]; then
    echo ""
    echo -e "${BLUE}Skipped — not installed (${#MISSING_APPS[@]}):${NC}"
    for app in "${MISSING_APPS[@]}"; do
      echo -e "  ${BLUE}⊘${NC} $app"
    done
  fi

  echo ""
}

#------------------------------------------------------------------------------
# Main Logic
#------------------------------------------------------------------------------

show_current() {
  if [[ -f "$THEMES_DIR/current" ]]; then
    cat "$THEMES_DIR/current"
  else
    echo "Unknown"
  fi
}

list_themes() {
  local current_theme=$(show_current)
  echo "Available themes:"
  for theme in "${THEMES[@]}"; do
    if [[ "$theme" == "$current_theme" ]]; then
      echo "   $theme"
    else
      echo "  - $theme"
    fi
  done
}

apply_theme() {
  local theme="$1"

  # Validate theme
  local valid=0
  for t in "${THEMES[@]}"; do
    if [[ "$t" == "$theme" ]]; then
      valid=1
      break
    fi
  done

  if [[ $valid -eq 0 ]]; then
    error "Invalid theme: $theme"
  fi

  echo ""
  info "Switching to theme: $theme"
  echo ""

  # Update all apps
  update_ghostty "$theme"
  update_kitty "$theme"
  update_wezterm "$theme"
  update_neovim "$theme"
  update_bat "$theme"
  update_btop "$theme"
  update_starship "$theme"
  update_lazygit "$theme"
  update_claude "$theme"
  update_pi "$theme"
  update_omp "$theme"
  update_herdr "$theme"
  update_herdr_app "$theme"
  update_rex "$theme"
  update_empryo "$theme"
  update_ghdash "$theme"
  update_superfile "$theme"
  update_tuxedo "$theme"
  update_yazi "$theme"
  update_mdterm "$theme"

  # Save current theme
  echo "$theme" >"$THEMES_DIR/current"

  echo ""
  success "Theme switched to: $theme"

  # Show categorized summary of what changed, was skipped, or missing
  print_summary

  # Show reload instructions
  reload_ghostty

  if [[ ${#UPDATED_APPS[@]} -gt 0 ]]; then
    echo ""
    info "Apps requiring restart: Neovim, WezTerm, Kitty, btop, gh-dash, Superfile, yazi, pi, omp"
  fi
}

# Parse arguments
case "${1:-}" in
--current | -c)
  show_current
  ;;
--list | -l)
  list_themes
  ;;
--help | -h)
  echo "Usage: theme-switch.sh [THEME|--current|--list|--help]"
  echo ""
  echo "Switch color themes across all applications."
  echo ""
  echo "Options:"
  echo "  THEME           Apply specified theme"
  echo "  --current, -c   Show current theme"
  echo "  --list, -l      List available themes"
  echo "  --help, -h      Show this help message"
  echo ""
  echo "Available themes:"
  for theme in "${THEMES[@]}"; do
    echo "  - $theme"
  done
  ;;
"")
  # No argument - show fzf picker
  if ! command -v fzf &>/dev/null; then
    error "fzf is not installed. Please install it or provide a theme name."
  fi

  # Get current theme
  current_theme=$(show_current)

  # Build theme list with indicator for current theme
  theme_list=""
  for theme in "${THEMES[@]}"; do
    if [[ "$theme" == "$current_theme" ]]; then
      theme_list+="$theme \n"
    else
      theme_list+="$theme\n"
    fi
  done

  selected=$(echo -e "$theme_list" | fzf \
    --height=50% \
    --reverse \
    --border \
    --color=16 \
    --header=" $current_theme" \
    --prompt="Select theme > " \
    --preview="$THEMES_DIR/theme-preview.sh {1}" \
    --preview-window=right:60% \
    --pointer="●" |
    awk '{print $1}')

  if [[ -n "$selected" ]]; then
    apply_theme "$selected"
  else
    info "No theme selected"
  fi
  ;;
*)
  # Theme name provided
  apply_theme "$1"
  ;;
esac
