#!/bin/sh
# nimbus-adwaita-switch.sh - point ~/.config/gtk-4.0/gtk.css at the light or
# dark Nimbus libadwaita override to match the session colour-scheme.
#
# One-shot:   nimbus-adwaita-switch.sh
# Live watch: nimbus-adwaita-switch.sh --watch   (re-runs on colour-scheme change)
#
# THEME_DIR is where adwaita-nimbus.css / adwaita-nimbus-dark.css are installed.
# By default it is the directory containing this script, so custom installation
# prefixes work. Override it with $NIMBUS_ADWAITA_DIR when necessary.
SCRIPT_DIR=$(CDPATH= cd "$(dirname "$0")" 2>/dev/null && pwd) || {
    echo "nimbus: cannot determine the theme directory" >&2
    exit 1
}
THEME_DIR="${NIMBUS_ADWAITA_DIR:-$SCRIPT_DIR}"
TARGET="$HOME/.config/gtk-4.0/gtk.css"

prepare_target() {
    if [ ! -e "$TARGET" ] && [ ! -L "$TARGET" ]; then
        return 0
    fi

    if [ -L "$TARGET" ]; then
        current=$(readlink "$TARGET")
        case "$current" in
            "$THEME_DIR/adwaita-nimbus.css"|"$THEME_DIR/adwaita-nimbus-dark.css")
                return 0
                ;;
        esac
    fi

    backup="$TARGET.before-nimbus"
    if [ -e "$backup" ] || [ -L "$backup" ]; then
        echo "nimbus: refusing to replace $TARGET" >&2
        echo "nimbus: move or remove $backup first" >&2
        return 1
    fi

    mv "$TARGET" "$backup" || return 1
    echo "nimbus: backed up $TARGET to $backup"
}

link_for_scheme() {
    scheme=$(gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null)
    case "$scheme" in
        *prefer-dark*) src="$THEME_DIR/adwaita-nimbus-dark.css" ;;
        *)             src="$THEME_DIR/adwaita-nimbus.css" ;;
    esac

    if [ ! -f "$src" ]; then
        echo "nimbus: override stylesheet not found: $src" >&2
        return 1
    fi

    prepare_target || return 1
    mkdir -p "$(dirname "$TARGET")" || return 1
    ln -sf "$src" "$TARGET" || return 1
    echo "nimbus: linked $TARGET -> $src"
}

link_for_scheme || exit 1

if [ "$1" = "--watch" ]; then
    gsettings monitor org.gnome.desktop.interface color-scheme | while read -r _; do
        link_for_scheme
    done
fi
