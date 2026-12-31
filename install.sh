#!/usr/bin/env bash
# A Mac-style layout for GNOME: downloads the extensions, then applies the settings.
# Works from a copy of the repo (./install.sh) or straight from the web (curl ... | bash).
# Safe to run again after an update. Undo everything with uninstall.sh
#
# Options:
#   --no-desktop   Leave general GNOME settings alone (accent, buttons, shortcuts)
set -euo pipefail

REPO_URL="${MACSTYLE_URL:-https://raw.githubusercontent.com/Soloredis/MacOS-Style-Gnome/main}"
EGO_URL="${EGO_URL:-https://extensions.gnome.org}"

# Everything runs inside main, so a download that gets cut off does nothing.
main() {

desktop=yes
for arg in "$@"; do
  case "$arg" in
    --no-desktop) desktop=no ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

STATE_DIR="$HOME/.local/share/macos-style-gnome"
BACKUP="$STATE_DIR/previous-settings"
OLD_TWEAKS="$STATE_DIR/previous-app-tweaks.css"
GTK_CSS="$HOME/.config/gtk-4.0/gtk.css"
EXT=/org/gnome/shell/extensions
BLUR=$EXT/blur-my-shell
BAR=$EXT/simple-taskbar
ENABLED=/org/gnome/shell/enabled-extensions
DISABLED=/org/gnome/shell/disabled-extensions
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as your normal user, not with sudo." >&2
  exit 1
fi

for tool in curl dconf gnome-extensions gnome-shell; do
  if ! command -v "$tool" >/dev/null; then
    echo "Missing '$tool'. Install it and run this again." >&2
    exit 1
  fi
done

# Get the app tweaks before changing anything: from this folder, or from the web.
HERE="$(dirname "${BASH_SOURCE[0]:-}")"
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "$HERE/apps/tweaks.css" ]; then
  cp "$HERE/apps/tweaks.css" "$TMP/tweaks.css"
elif ! curl -fsSL "$REPO_URL/apps/tweaks.css" -o "$TMP/tweaks.css"; then
  echo "Couldn't download the app tweaks. Nothing was changed." >&2
  exit 1
fi

# "GNOME Shell 51.1" -> 51
gnome_version="$(gnome-shell --version | grep -oE '[0-9]+' | head -n 1)"

installed() {
  [ -d "$HOME/.local/share/gnome-shell/extensions/$1" ] ||
    [ -d "/usr/share/gnome-shell/extensions/$1" ]
}

# Download an extension from extensions.gnome.org, matched to this GNOME version.
download() {
  local info path
  info="$(curl -fsSL "$EGO_URL/extension-info/?uuid=$1&shell_version=$gnome_version")" || return 1
  path="$(grep -oE '"download_url": *"[^"]+"' <<<"$info" | cut -d'"' -f4)" || return 1
  curl -fsSL "$EGO_URL$path" -o "$TMP/extension.zip" || return 1
  gnome-extensions install --force "$TMP/extension.zip" || return 1
}

echo "Extensions for GNOME $gnome_version:"
ready=()
while read -r uuid need name; do
  # Ubuntu ships its own copy of this one, and two at once would clash.
  if [ "$uuid" = appindicatorsupport@rgcjonas.gmail.com ] && installed ubuntu-appindicators@ubuntu.com; then
    echo "  skipped    $name (Ubuntu has its own)"
    continue
  fi
  if installed "$uuid"; then
    echo "  have it    $name"
  elif download "$uuid" </dev/null 2>"$TMP/error"; then
    echo "  installed  $name"
  elif [ "$need" = required ]; then
    echo "  FAILED     $name" >&2
    cat "$TMP/error" >&2
    echo "The layout needs $name, so setup stopped. No settings were changed." >&2
    exit 1
  else
    echo "  not found  $name (no version for GNOME $gnome_version, or the download failed)"
    continue
  fi
  ready+=("$uuid")
done <<'EOF'
simple-taskbar@sultech required Simple Desktop
globalmenu@ShiroOSL.github.io required Global Menu
blur-my-shell@aunetx required Blur my Shell
sanket@narkagni optional Sanket
gnome-ui-tune@itstime.tech optional Gnome 4x, 5x UI Improvements
user-theme@gnome-shell-extensions.gcampax.github.com optional User Themes
gnome-mosaic@jardon.github.com optional Mosaic
rounded-window-corners@ztrahmet.github.io optional Rounded Window Corners Native
workspace-indicator@gnome-shell-extensions.gcampax.github.com optional Workspace Indicator
appindicatorsupport@rgcjonas.gmail.com optional AppIndicator Support
EOF

# Path, then value ("reset" means the default).
SETTINGS="
/org/gnome/shell/disable-user-extensions false
/org/gnome/desktop/interface/color-scheme 'prefer-dark'
$EXT/user-theme/name reset
$BLUR/panel/pipeline 'pipeline_classic_light_background'
$BLUR/panel/pipeline-auto-mode false
$BLUR/panel/static-blur false
$BLUR/panel/unblur-in-overview false
$BLUR/popup/pipeline 'pipeline_classic_light_background'
$BLUR/popup/pipeline-auto-mode false
$BLUR/popup/pipeline-dialog-backdrop 'pipeline_default'
$BLUR/dash-to-dock/pipeline 'pipeline_classic_light_background'
$BLUR/dash-to-dock/pipeline-auto-mode false
$BLUR/dash-to-dock/static-blur false
$BLUR/overview/pipeline-auto-mode false
$BLUR/screenshot/pipeline-auto-mode false
$BLUR/appfolder/override-background false
$BLUR/applications/blur false
$BAR/active-panel-mode 'default-panel'
$BAR/default-gnome-panel true
$BAR/dock/dock-mode true
$BAR/dock/dock-mode-initialized true
$BAR/dock/dock-position 'bottom'
$BAR/dock/blur-my-shell-dock-mode 'dock'
$BAR/panel-position 'top'
$BAR/panel-height 32
$BAR/panel-button-padding 12
$BAR/clock-position 'right'
$BAR/icon-size 48
$BAR/hide-dash-enabled false
$BAR/launch-to-desktop-enabled true
$BAR/dock/dock-launch-to-desktop-enabled true
$BAR/show-desktop-button-visible false
$BAR/show-pinned-app-separator true
$BAR/subtle-screen-indicators false
$BAR/volume-mixer-enabled false
$BAR/spotlight-enabled true
$BAR/workspace-scroll-action 'do-nothing'
$BAR/scroll-icon-action 'do-nothing'
$BAR/dock/dock-workspace-scroll-action 'do-nothing'
$BAR/windows-start-menu-enabled true
$BAR/gnome-start-button-visible true
$BAR/start-button-custom-icon 'theme:app-grid'
$BAR/start-menu-super-key false
$BAR/start-menu-power-options-enabled false
$BAR/start-menu-pinned-apps ['discord.desktop', 'com.unity.UnityHub.desktop', 'com.jetbrains.Rider.desktop', 'org.gnome.TextEditor.desktop', 'org.kde.krita.desktop', 'com.bitwig.BitwigStudio.desktop', 'org.gnome.Characters.desktop', 'org.gnome.Calculator.desktop', 'org.gnome.clocks.desktop', 'com.mattjakeman.ExtensionManager.desktop', 'org.gnome.SystemMonitor.desktop', 'org.gnome.Logs.desktop', 'org.libreoffice.LibreOffice.base.desktop', 'org.libreoffice.LibreOffice.calc.desktop', 'org.libreoffice.LibreOffice.impress.desktop', 'org.libreoffice.LibreOffice.draw.desktop', 'arch-update.desktop', 'org.gnome.Software.desktop', 'io.github.kolunmi.Bazaar.desktop']
$BAR/panel-theme reset
$BAR/panel-theme-follow-system reset
$BAR/custom-panel-color-enabled reset
$BAR/custom-panel-color reset
$BAR/transparency-enabled reset
$BAR/transparency-level reset
$BAR/taskbar-floating reset
$BAR/taskbar-corner-radius reset
$BAR/show-start-button-separator reset
$BAR/activities-button-visible reset
$BAR/start-menu-follow-panel-theme reset
$BAR/start-menu-theme reset
$EXT/globalmenu/logo-custom-icon-path '/usr/share/icons/Adwaita/symbolic/actions/view-app-grid-symbolic.svg'
$EXT/globalmenu/logo-icon-size 22
$EXT/globalmenu/hide-overview-button true
$EXT/globalmenu/show-log-out false
$EXT/globalmenu/show-indicator true
$EXT/globalmenu/menu-app-enabled true
$EXT/globalmenu/menu-file-enabled true
$EXT/globalmenu/menu-edit-enabled true
$EXT/globalmenu/menu-view-enabled true
$EXT/globalmenu/menu-go-enabled true
$EXT/globalmenu/menu-window-enabled true
$EXT/globalmenu/menu-help-enabled true
$EXT/globalmenu/hide-qs-background-apps true
$EXT/globalmenu/hide-qs-battery true
$EXT/globalmenu/hide-qs-lock true
$EXT/globalmenu/hide-qs-power-icon true
$EXT/globalmenu/hide-qs-power-menu true
$EXT/globalmenu/hide-qs-screenshot true
$EXT/globalmenu/hide-qs-settings true
$EXT/sanket/calendar-layout 'stacked'
$EXT/sanket/notification-layout 'merged'
$EXT/sanket/show-date-header true
$EXT/sanket/show-events false
$EXT/sanket/show-setup-hints false
$EXT/gnome-mosaic/tile-by-default true
$EXT/gnome-mosaic/show-indicator false
$EXT/gnome-mosaic/gap-inner uint32 2
$EXT/gnome-mosaic/gap-outer uint32 2
$EXT/gnome-mosaic/active-hint-border-width uint32 4
$EXT/gnome-mosaic/focus-left ['<Alt>Left']
$EXT/gnome-mosaic/focus-right ['<Alt>Right']
$EXT/gnome-mosaic/focus-up ['<Alt>Up']
$EXT/gnome-mosaic/focus-down ['<Alt>Down']
$EXT/gnome-mosaic/tile-orientation ['<Shift><Super>o']
$EXT/gnome-mosaic/resize-grow-left @as []
$EXT/gnome-mosaic/resize-grow-right @as []
$EXT/gnome-mosaic/resize-grow-up @as []
$EXT/gnome-mosaic/resize-grow-down @as []
$EXT/gnome-mosaic/resize-shrink-left @as []
$EXT/gnome-mosaic/resize-shrink-right @as []
$EXT/gnome-mosaic/resize-shrink-up @as []
$EXT/gnome-mosaic/resize-shrink-down @as []
"

if [ "$desktop" = yes ]; then
  SETTINGS+="
/org/gnome/desktop/interface/accent-color 'blue'
/org/gnome/desktop/interface/enable-hot-corners false
/org/gnome/desktop/wm/preferences/button-layout 'appmenu:minimize,maximize,close'
/org/gnome/desktop/wm/keybindings/close ['<Alt>q']
/org/gnome/desktop/wm/keybindings/minimize ['<Alt>h']
/org/gnome/shell/keybindings/show-screenshot-ui ['<Shift><Super>s']
/org/gnome/mutter/edge-tiling false
"
  # Only pick the icon theme if it's there, otherwise icons would go missing.
  for dir in "$HOME/.local/share/icons" "$HOME/.icons" /usr/share/icons; do
    if [ -d "$dir/Adwair" ]; then
      SETTINGS+="/org/gnome/desktop/interface/icon-theme 'Adwair'
"
      break
    fi
  done
fi

# If the other look is installed, put back what it changed before applying this one.
# Otherwise its settings would be saved here as "yours" and never get undone.
# The extension lists are the exception. Both looks share most extensions, and
# turning those off and straight back on can leave GNOME with them stuck off. So the
# original lists are only noted here, and the current ones are edited once, at the end.
undo_look() {
  local dir="$HOME/.local/share/$1" marker="$2" name="$3" key value
  local css="$HOME/.config/gtk-4.0/gtk.css"
  local mode_change=/org/gnome/shell/extensions/simple-taskbar/panel-profile-transition
  [ -f "$dir/previous-settings" ] || return 0
  echo
  echo "Switching from $name. Undoing its settings first."
  dconf write "$mode_change" true
  while read -r key value; do
    [ -n "$key" ] || continue
    if [ "$key" = "$ENABLED" ] || [ "$key" = "$DISABLED" ]; then
      grep -q "^$key " "$BACKUP" || echo "$key $value" >>"$BACKUP"
    elif [ "$value" = reset ]; then
      dconf reset "$key"
    else
      dconf write "$key" "$value"
    fi
  done <"$dir/previous-settings"
  dconf reset "$mode_change"
  if [ -f "$css" ] && grep -q "$marker: begin" "$css" && grep -q "$marker: end" "$css"; then
    sed -i --follow-symlinks "/$marker: begin/,/$marker: end/d" "$css"
  fi
  if [ -f "$dir/previous-app-tweaks.css" ]; then
    mkdir -p "$(dirname "$css")"
    cat "$dir/previous-app-tweaks.css" >>"$css"
  fi
  rm -f "$dir/previous-settings" "$dir/previous-app-tweaks.css"
  rmdir "$dir" 2>/dev/null || true
}
mkdir -p "$STATE_DIR"
touch "$BACKUP"
undo_look gnome-darktext gnome-darktext Twilight-Yaru

# Remember each old value once, so running this again doesn't overwrite it.
remember() {
  local old
  if ! grep -q "^$1 " "$BACKUP"; then
    old="$(dconf read "$1")"
    echo "$1 ${old:-reset}" >>"$BACKUP"
  fi
}
remember "$ENABLED"
remember "$DISABLED"
while read -r key _; do
  [ -n "$key" ] || continue
  remember "$key"
done <<<"$SETTINGS"

# Simple Desktop keeps separate settings for each mode and swaps them when the
# mode changes. This tells it to leave them alone until everything is written.
dconf write "$BAR/panel-profile-transition" true
while read -r key value; do
  [ -n "$key" ] || continue
  if [ "$value" = reset ]; then
    dconf reset "$key"
  else
    dconf write "$key" "$value"
  fi
done <<<"$SETTINGS"
dconf reset "$BAR/panel-profile-transition"

# Files and Settings tweaks. Older versions of these came from my earlier guide
# ("Custom tweaks") or the Twilight-Yaru theme, so swap them out and keep a copy.
mkdir -p "$(dirname "$GTK_CSS")"
touch "$GTK_CSS"
for name in "Custom tweaks" gnome-darktext macos-style-gnome; do
  if grep -q "$name: begin" "$GTK_CSS" && grep -q "$name: end" "$GTK_CSS"; then
    if [ "$name" != macos-style-gnome ]; then
      sed -n "/$name: begin/,/$name: end/p" "$GTK_CSS" >>"$OLD_TWEAKS"
    fi
    sed -i --follow-symlinks "/$name: begin/,/$name: end/d" "$GTK_CSS"
  fi
done
if [ -s "$GTK_CSS" ] && [ -n "$(tail -c 1 "$GTK_CSS")" ]; then
  echo >>"$GTK_CSS"
fi
{
  echo "/* macos-style-gnome: begin */"
  cat "$TMP/tweaks.css"
  echo "/* macos-style-gnome: end */"
} >>"$GTK_CSS"

# Turn the extensions on. New ones can't be enabled the usual way until the next login.
list="$(dconf read "$ENABLED")"
list="${list#@as }"
list="${list#[}"
list="${list%]}"
# Weather or Not belongs to Twilight-Yaru and would get in the way here.
# Earlier versions of this setup used the last two, and they clash with what replaced them.
for uuid in weatherornot@somepaulo.github.io \
  just-perfection-desktop@just-perfection simple-weather@romanlefler.com; do
  list="$(sed "s/'$uuid'\(, \)\{0,1\}//; s/, $//" <<<"$list")"
done
for uuid in "${ready[@]}"; do
  case "$list" in
    *"'$uuid'"*) ;;
    *) list="${list:+$list, }'$uuid'" ;;
  esac
done
dconf write "$ENABLED" "[$list]"

# GNOME also keeps a list of extensions you've turned off, and it wins over the
# list above. Take these ones off it, or they'd stay off.
list="$(dconf read "$DISABLED")"
list="${list#@as }"
list="${list#[}"
list="${list%]}"
for uuid in "${ready[@]}"; do
  list="$(sed "s/'$uuid'\(, \)\{0,1\}//; s/, $//" <<<"$list")"
done
if [ -n "$list" ]; then
  dconf write "$DISABLED" "[$list]"
else
  dconf reset "$DISABLED"
fi

if [ -d /usr/share/gnome-shell/extensions/ubuntu-dock@ubuntu.com ]; then
  echo
  echo "Ubuntu: its own dock will show as well as this one. To turn it off:"
  echo "  gnome-extensions disable ubuntu-dock@ubuntu.com"
fi
if [ -d /usr/share/gnome-shell/extensions/tiling-assistant@ubuntu.com ]; then
  echo
  echo "Ubuntu: Enhanced Tiling does the same job as Mosaic, and the two can clash. To turn it off:"
  echo "  gnome-extensions disable tiling-assistant@ubuntu.com"
fi

echo
echo "All done. Log out and back in to finish, then set your city in the GNOME Weather app."
echo "To log out: gnome-session-quit --logout"
}

main "$@"
