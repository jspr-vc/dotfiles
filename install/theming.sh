#!/usr/bin/env bash
# Cursor and icon theme for GTK apps. Caelestia owns the colours.

step "theming"

cursor_theme="Bibata-Modern-Ice"
cursor_size=24
icon_theme="Tela-circle-dracula"

# Without a session bus gsettings writes to memory and exits 0, so nothing sticks.
if [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
    gsettings set org.gnome.desktop.interface cursor-theme "$cursor_theme"
    gsettings set org.gnome.desktop.interface cursor-size "$cursor_size"
    gsettings set org.gnome.desktop.interface icon-theme "$icon_theme"
    gsettings set org.gnome.desktop.interface color-scheme prefer-dark
    info "gsettings: cursor $cursor_theme/$cursor_size, icons $icon_theme, prefer-dark"
else
    warn "no session bus; log in on a TTY and rerun --only theming"
fi

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v hyprctl &>/dev/null; then
    hyprctl setcursor "$cursor_theme" "$cursor_size" >/dev/null || warn "hyprctl setcursor failed"
fi

# Claude Desktop sends its notification icon as a file:// URL, which caelestia
# looks up as an icon theme name and draws as a checkerboard. Put an icon at the
# path that lookup tries: a bare glyph, since the app's square tile looks shrunken
# in the round frame. ~/.icons/hicolor has no icon cache to hide it.
# Fixed upstream after caelestia-shell 2.6.0; drop this once that is released.
claude_icon="${HOME}/.icons/hicolor/512x512/apps/file:/usr/lib/claude-desktop/resources/icon.png"
rm -f "${claude_icon}.png"
install -Dm644 "${DOTFILES}/install/claude-notification.svg" "${claude_icon}.svg"
