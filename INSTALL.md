# Installing Nimbus

Nimbus contains a compiled GTK2 theme engine, GTK3 and GTK4 stylesheets,
Metacity/Marco window decorations, and an icon theme. A complete installation
uses the autotools build. If you only want to try the GTK3 and GTK4 styles, you
can instead copy those files into your user theme directory without compiling
anything.

The installed theme names are:

- `nimbus`
- `dark-nimbus`
- `light-nimbus`

The dark and light variants provide different GTK2 and Metacity/Marco colors.
As on the GTK3 branch from which this port was made, their GTK3 and GTK4 files
currently share the main Nimbus stylesheet.

## Complete system installation

This route installs every part of Nimbus and is required for GTK2 support.

### Build requirements

Package names vary by operating system. Install the packages that provide:

- a C compiler, `pkg-config`, GNU make, autoconf, automake, and libtool
- `gnome-autogen.sh` (normally provided by `gnome-common`)
- intltool 0.23 or newer and GNU gettext
- GTK2 development headers and libraries
- `gdk-pixbuf-csource`
- `icon-naming-utils` 0.8.1 or newer

OpenIndiana package builds should use the
[Nimbus oi-userland component](https://github.com/OpenIndiana/oi-userland/tree/oi/hipster/components/desktop/nimbus/)
instead of installing an unmanaged copy over system files.

### Build and install

From the repository root:

```sh
./autogen.sh --prefix=/usr
make
sudo make install
```

Run only the installation step with elevated privileges. Do not run
`autogen.sh` or `make` with `sudo`.

The prefix controls the destination. With `--prefix=/usr`, themes go under
`/usr/share/themes`, icons under `/usr/share/icons`, and the GTK2 engine under
`/usr/lib` (or the platform's configured library directory). If your operating
system packages locally built software under `/usr/local`, use
`--prefix=/usr/local` instead.

Packagers can stage the installation without writing to the live root:

```sh
make DESTDIR=/path/to/package-root install
```

After a system install, refresh the Nimbus icon cache when the command is
available:

```sh
sudo gtk-update-icon-cache -f /usr/share/icons/nimbus
```

Adjust that path if a different prefix was used.

## User-local GTK3 and GTK4 installation

This route requires no build dependencies or root access. It installs the
main `nimbus` GTK3 and GTK4 styles only; it does not install the compiled GTK2
engine, icons, window decorations, or the `dark-nimbus` and `light-nimbus`
variants.

Run these commands from the repository root:

```sh
THEME_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/themes"
install -d "$THEME_HOME/nimbus/gtk-3.0"
install -d "$THEME_HOME/nimbus/gtk-4.0"

sed 's/^_Name=/Name=/; s/^_Comment=/Comment=/' index.theme.in \
    > "$THEME_HOME/nimbus/index.theme"

cp gtk-engine/gtk-3.0/*.css "$THEME_HOME/nimbus/gtk-3.0/"
cp gtk-engine/gtk-3.0/settings.ini gtk-engine/gtk-3.0/thumbnail.png \
    "$THEME_HOME/nimbus/gtk-3.0/"
cp -R gtk-engine/gtk-3.0/apps gtk-engine/gtk-3.0/assets \
    "$THEME_HOME/nimbus/gtk-3.0/"

cp gtk-engine/gtk-4.0/*.css "$THEME_HOME/nimbus/gtk-4.0/"
cp gtk-engine/gtk-4.0/settings.ini gtk-engine/gtk-4.0/thumbnail.png \
    gtk-engine/gtk-4.0/nimbus-adwaita-switch.sh \
    "$THEME_HOME/nimbus/gtk-4.0/"
cp -R gtk-engine/gtk-4.0/assets "$THEME_HOME/nimbus/gtk-4.0/"
```

If an older desktop does not search the XDG theme directory, use
`$HOME/.themes` as `THEME_HOME` instead.

## Selecting and testing Nimbus

Select Nimbus in the desktop's Appearance settings. After a complete install,
MATE users can choose `Nimbus` for Controls, Icons, and the window border.
After the user-local GTK3/GTK4 install, choose `Nimbus` for Controls only and
keep the existing icon and window-border themes. Log out and back in if
applications or the window manager keep the old theme cached.

You can test an application without changing the desktop-wide setting:

```sh
GTK_THEME=nimbus gtk3-demo
GTK_THEME=nimbus gtk4-widget-factory
```

Depending on the operating system, the demo programs may have different names
or may be supplied by separate development-tool packages. OpenIndiana also
provides:

```sh
GTK2_RC_FILES=/usr/share/themes/nimbus/gtk-2.0/gtkrc \
    /usr/demo/jds/bin/gtk-demo
GTK_THEME=nimbus /usr/demo/jds/bin/gtk3-demo
```

Check ordinary GTK2, GTK3, and GTK4 applications as well as MATE window
decorations. The default or suggested button should retain the animated blue
Nimbus pulse when animations are enabled.

## Libadwaita applications

Libadwaita applications do not normally honor `GTK_THEME`. Nimbus therefore
ships optional user-level override stylesheets:

- `adwaita-nimbus.css` for a light session
- `adwaita-nimbus-dark.css` for a dark session

These are global GTK4 user overrides, so enabling one affects all GTK4 and
libadwaita applications for that user. The result is a Nimbus recolor and
widget-shape adjustment, not a complete replacement of libadwaita's layout.

After a complete `/usr` installation, select the correct stylesheet once with:

```sh
/usr/share/themes/nimbus/gtk-4.0/nimbus-adwaita-switch.sh
```

Use the corresponding path below `/usr/local` if that was your prefix. The
helper normally finds the stylesheets from its own installed directory.

For a user-local installation:

```sh
THEME_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/themes"
"$THEME_HOME/nimbus/gtk-4.0/nimbus-adwaita-switch.sh"
```

Add `--watch` to keep the override synchronized with GNOME's
`color-scheme` setting during the session. The helper creates
`~/.config/gtk-4.0/gtk.css` as a symlink. If that path already contains
unrelated user CSS, it is first preserved as
`~/.config/gtk-4.0/gtk.css.before-nimbus`; if that backup already exists, the
helper stops without changing either file.

To disable the override:

```sh
rm "$HOME/.config/gtk-4.0/gtk.css"
```

If a backup was created, restore it with:

```sh
mv "$HOME/.config/gtk-4.0/gtk.css.before-nimbus" \
   "$HOME/.config/gtk-4.0/gtk.css"
```

## Uninstalling

For a complete system installation, run this from the same configured build
tree and use the same prefix:

```sh
sudo make uninstall
```

For the user-local GTK3/GTK4 installation:

```sh
THEME_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/themes"
rm -rf "$THEME_HOME/nimbus"
```

Remove or restore the libadwaita override separately as described above.

## Troubleshooting

- If GTK cannot find Nimbus, check that the selected theme directory contains
  `gtk-3.0/gtk.css` or `gtk-4.0/gtk.css`.
- If controls render without images, make sure the entire `assets` directory
  was copied along with the stylesheets.
- If GTK2 reports that it cannot load the Nimbus engine, use the complete
  build and ensure its library prefix matches the GTK2 installation.
- If `GTK_THEME=nimbus` changes normal GTK4 programs but not a GNOME
  application, that application probably uses libadwaita; see the section
  above.
