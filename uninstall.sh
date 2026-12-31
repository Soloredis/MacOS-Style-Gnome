#!/usr/bin/env bash
# Puts back the settings and app tweaks from before install.sh first ran.
#
# Options:
#   --remove-extensions   Also delete the extensions this setup uses
set -euo pipefail

main() {

remove=no
for arg in "$@"; do
  case "$arg" in
    --remove-extensions) remove=yes ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

# Extensions this setup uses. Only ones in your home folder can be removed.
remove_extensions() {
  local uuid dir
  echo "Removing extensions:"
  for uuid in \
    blur-my-shell@aunetx \
    simple-taskbar@sultech \
    gnome-ui-tune@itstime.tech \
    gnome-mosaic@jardon.github.com \
    rounded-window-corners@ztrahmet.github.io \
    workspace-indicator@gnome-shell-extensions.gcampax.github.com \
    appindicatorsupport@rgcjonas.gmail.com \
    user-theme@gnome-shell-extensions.gcampax.github.com \
    globalmenu@ShiroOSL.github.io \
    sanket@narkagni; do
    dir="$HOME/.local/share/gnome-shell/extensions/$uuid"
    if [ -d "$dir" ]; then
      gnome-extensions uninstall "$uuid" 2>/dev/null || rm -rf "$dir"
      echo "  removed    $uuid"
    elif [ -d "/usr/share/gnome-shell/extensions/$uuid" ]; then
      echo "  left       $uuid (installed by your system)"
    fi
  done
}

STATE_DIR="$HOME/.local/share/macos-style-gnome"
BACKUP="$STATE_DIR/previous-settings"
OLD_TWEAKS="$STATE_DIR/previous-app-tweaks.css"
GTK_CSS="$HOME/.config/gtk-4.0/gtk.css"
MODE_CHANGE=/org/gnome/shell/extensions/simple-taskbar/panel-profile-transition

if [ ! -f "$BACKUP" ]; then
  echo "No saved settings found, so your settings stay as they are."
else

# Stops Simple Desktop swapping its own saved settings in halfway through.
dconf write "$MODE_CHANGE" true
while read -r key value; do
  [ -n "$key" ] || continue
  if [ "$value" = reset ]; then
    dconf reset "$key"
  else
    dconf write "$key" "$value"
  fi
done <"$BACKUP"
dconf reset "$MODE_CHANGE"
fi

if [ -f "$GTK_CSS" ]; then
  if grep -q "macos-style-gnome: begin" "$GTK_CSS" && grep -q "macos-style-gnome: end" "$GTK_CSS"; then
    sed -i --follow-symlinks '/macos-style-gnome: begin/,/macos-style-gnome: end/d' "$GTK_CSS"
  fi
  if [ -f "$OLD_TWEAKS" ]; then
    cat "$OLD_TWEAKS" >>"$GTK_CSS"
  fi
  if [ ! -L "$GTK_CSS" ] && [ ! -s "$GTK_CSS" ]; then
    rm "$GTK_CSS"
  fi
fi

rm -f "$BACKUP" "$OLD_TWEAKS"
rmdir "$STATE_DIR" 2>/dev/null || true

if [ "$remove" = yes ]; then
  remove_extensions
else
  echo "Your extensions are still installed. To delete them too, use --remove-extensions."
fi
echo "Done. Log out and back in to finish."
}

main "$@"
