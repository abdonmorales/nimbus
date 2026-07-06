#!/bin/sh
# nimbus-adwaita-switch.sh - point ~/.config/gtk-4.0/gtk.css at the light or
# dark Nimbus libadwaita override to match the session colour-scheme.
#
# One-shot:   nimbus-adwaita-switch.sh
# Live watch: nimbus-adwaita-switch.sh --watch   (re-runs on colour-scheme change)
#
# THEME_DIR is where adwaita-nimbus.css / adwaita-nimbus-dark.css are installed
# (system default shown; override with $NIMBUS_ADWAITA_DIR).
THEME_DIR="${NIMBUS_ADWAITA_DIR:-/usr/share/themes/nimbus/gtk-4.0}"
TARGET="$HOME/.config/gtk-4.0/gtk.css"

link_for_scheme() {
    scheme=$(gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null)
    case "$scheme" in
        *prefer-dark*) src="$THEME_DIR/adwaita-nimbus-dark.css" ;;
        *)             src="$THEME_DIR/adwaita-nimbus.css" ;;
    esac
    mkdir -p "$(dirname "$TARGET")"
    ln -sf "$src" "$TARGET"
    echo "nimbus: linked $TARGET -> $src"
}

link_for_scheme

if [ "$1" = "--watch" ]; then
    gsettings monitor org.gnome.desktop.interface color-scheme | while read -r _; do
        link_for_scheme
    done
fi
