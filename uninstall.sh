#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  Madar — remove everything and go back to stock Ubuntu
#
#  Run from your home folder (the script deletes ~/madar at the end):
#    cp ~/madar/uninstall.sh /tmp/ && bash /tmp/uninstall.sh
#
#  Leaves alone: your files, your apps, git/jq/curl and other general tools,
#  compilers, and the "always on / lid" setting if you made one.
# ─────────────────────────────────────────────────────────────
set -u

say()  { printf '\n\033[1;33m▸ %s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }

if [ "$(id -u)" = 0 ]; then
  echo "Run this as your normal user (not with sudo)."; exit 1
fi

# ── 1. GNOME settings back to defaults ───────────────────────
say "Resetting GNOME settings"
r() { gsettings reset "$1" "$2" 2>/dev/null || true; }

for k in color-scheme accent-color icon-theme font-name document-font-name monospace-font-name \
         clock-show-weekday show-battery-percentage; do
  r org.gnome.desktop.interface "$k"
done
r org.gnome.desktop.wm.preferences titlebar-font
r org.gnome.desktop.wm.preferences button-layout
r org.gnome.mutter center-new-windows
r org.gnome.mutter edge-tiling
for k in switch-windows switch-windows-backward switch-applications switch-applications-backward; do
  r org.gnome.desktop.wm.keybindings "$k"
done
gsettings reset-recursively org.gnome.shell.extensions.dash-to-dock 2>/dev/null || true
r org.gnome.desktop.input-sources xkb-options
r org.gnome.desktop.peripherals.touchpad tap-to-click
r org.gnome.desktop.peripherals.touchpad natural-scroll
for k in picture-uri picture-uri-dark picture-options; do r org.gnome.desktop.background "$k"; done
r org.gnome.desktop.screensaver picture-uri
ok "settings reset"

# ── 2. Extensions added for Madar ────────────────────────────
say "Removing the extensions we added"
# Madar shell theme off first (its settings live inside the extension)
dir="$(ls -d "$HOME"/.local/share/gnome-shell/extensions/user-theme@*/schemas 2>/dev/null | head -1)"
[ -n "$dir" ] && gsettings --schemadir "$dir" reset org.gnome.shell.extensions.user-theme name 2>/dev/null || true

for uuid in blur-my-shell@aunetx \
            user-theme@gnome-shell-extensions.gcampax.github.com \
            search-light@icedman.github.com \
            clipboard-indicator@tudmotu.com \
            clipboard-history@alexsaveau.dev; do
  if [ -d "$HOME/.local/share/gnome-shell/extensions/$uuid" ]; then
    gnome-extensions uninstall "$uuid" 2>/dev/null || true
    rm -rf "$HOME/.local/share/gnome-shell/extensions/$uuid"
    ok "removed $uuid"
  fi
done

# ── 3. Madar files ───────────────────────────────────────────
say "Deleting Madar files"
rm -rf "$HOME/.config/hypr" \
       "$HOME/.config/quickshell" \
       "$HOME/.config/madar-backup" \
       "$HOME/.config/xdg-desktop-portal/hyprland-portals.conf" \
       "$HOME/.config/fontconfig/fonts.conf" \
       "$HOME/.local/state/madar.json" \
       "$HOME/.local/share/madar" \
       "$HOME/.local/share/backgrounds/madar" \
       "$HOME/.local/share/themes/Madar" \
       "$HOME/.local/share/applications/org.gnome.Settings.desktop"
rm -rf "$HOME"/.local/share/icons/WhiteSur*
rm -rf "${XDG_RUNTIME_DIR:-/tmp}/madar-max" "${XDG_RUNTIME_DIR:-/tmp}/madar-clip"
rmdir "$HOME/.config/xdg-desktop-portal" "$HOME/.config/fontconfig" 2>/dev/null || true
fc-cache -f >/dev/null 2>&1 || true
ok "files deleted"

# ── 4. Packages that only Madar used ─────────────────────────
say "Removing Hyprland and the other Madar packages (asks for your password)"
sudo apt remove -y hyprland hyprland-dev quickshell kitty xdg-desktop-portal-hyprland \
                   fuzzel cliphist wlsunset hypridle gnome-shell-extension-manager 2>/dev/null \
  || sudo apt remove -y $(for p in hyprland hyprland-dev quickshell kitty xdg-desktop-portal-hyprland \
                                   fuzzel cliphist wlsunset hypridle gnome-shell-extension-manager; do
                            dpkg -s "$p" >/dev/null 2>&1 && echo "$p"; done)
sudo add-apt-repository -y --remove ppa:avengemedia/danklinux 2>/dev/null || true
sudo apt autoremove -y
ok "packages removed"

# ── 5. The project folder ────────────────────────────────────
say "Deleting ~/madar"
rm -rf "$HOME/madar"
ok "deleted"

say "Done"
echo "  Log out and back in (or restart) to see stock Ubuntu."
