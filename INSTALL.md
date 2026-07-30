# Building and Installing Nimbus

Nimbus is a GTK2/GTK3 theme (plus a Metacity window-manager theme and a
matching icon theme) for OpenIndiana/MATE, built with the standard GNU
autotools (`autoconf`/`automake`/`libtool`). This document describes how to
build it from a source checkout on this branch (`main`), which ships **GTK2
and GTK3 only** — there is no GTK4 support here.

> **Note:** The top-level `README` states that the officially supported way
> to build and package Nimbus for OpenIndiana is via the
> [oi-userland](https://github.com/OpenIndiana/oi-userland/tree/oi/hipster/components/desktop/nimbus/)
> component, which wraps the steps below with the correct dependency set for
> the distribution. The instructions in this file cover building directly
> from this repository, e.g. for local testing/development.

## 1. Build Dependencies

These are the dependencies actually declared in `configure.ac` and
`autogen.sh` (not guessed):

- **automake >= 1.9** — `autogen.sh` sets `REQUIRED_AUTOMAKE_VERSION=1.9`.
- **gnome-common** — `autogen.sh` sources `gnome-autogen.sh`, which is
  provided by the `gnome-common` package (it is *not* vendored in this
  repo). It must be on `$PATH` for `./autogen.sh` to work.
- **intltool >= 0.23** — `AC_PROG_INTLTOOL([0.23])`, used for the
  `@INTLTOOL_THEME_RULE@` that generates `.theme` files from `.theme.in`
  files.
- **pkg-config** — used throughout for library and metadata checks.
- **GTK2 development files: `gtk+-2.0 >= 2.0.0`** —
  `PKG_CHECK_MODULES(GTK2, gtk+-2.0 >= 2.0.0)`. This is required because the
  Nimbus GTK2 engine (`gtk-engine/`) is compiled C code linked against GTK2
  (`libnimbus.la`).
  - Note: `configure.ac` does **not** declare any `pkg-config` check for
    GTK3. The GTK3 theme in `gtk-engine/gtk-3.0/` is pure CSS/data (no C
    code is compiled against GTK3), so there is no enforced GTK3 version
    dependency at configure time — you simply need a GTK3 (MATE-compatible)
    install at runtime to see the theme applied.
- **libtool** — `AC_LIBTOOL_WIN32_DLL` / `AM_PROG_LIBTOOL`, needed to build
  the `libnimbus.la` GTK2 engine module.
- **A C compiler** — `AC_PROG_CC`, for the GTK2 engine sources.
- **gdk-pixbuf-csource** — `AC_PATH_PROG(GDK_PIXBUF_CSOURCE, gdk-pixbuf-csource, no)`.
  Used by `gtk-engine/images/Makefile.am` to convert the theme's PNG assets
  into an embeddable `images.h` C header at build time. If this tool isn't
  found, configure does not hard-fail, but the build of `gtk-engine/images`
  will fail later since `images.h` cannot be generated.
- **icon-naming-utils >= 0.8.1** — checked via
  `PKG_CHECK_EXISTS(icon-naming-utils >= 0.8.1, ...)`. Unlike
  `gdk-pixbuf-csource`, this one **is a hard requirement**: if it's missing,
  `configure` aborts with:
  ```
  icon-naming-utils >= 0.8.1 is required to build and install the nimbus
  icon theme
  ```
  It's used to provide `icon-name-mapping`, invoked as `$(ICONMAP)` in every
  `icons/<size>/<context>/Makefile.am` to create the legacy/GNOME
  icon-name aliases.
- **gettext** (`AM_GLIB_GNU_GETTEXT`) — for the `po/` translation
  infrastructure. Note that `po/LINGUAS` is currently empty and
  `po/POTFILES.in` lists only `index.theme.in`, so there are no shipped
  translations at present; gettext support exists mostly as scaffolding.

## 2. Building

From a fresh git checkout:

```sh
./autogen.sh
./configure
make
```

### `./autogen.sh`

Runs `gnome-autogen.sh` (from `gnome-common`), which in turn invokes
`aclocal`, `autoheader`, `automake`, and `autoconf` for you, then generates a
`configure` script and runs it. It sanity-checks that it's being run from
the Nimbus source tree by looking for
`metacity/metacity-theme-1.xml`.

### `./configure`

`configure.ac` does **not** define any `AC_ARG_ENABLE`/`AC_ARG_WITH`
options — there are no Nimbus-specific `--enable-*`/`--with-*` flags to pass.
Only stock autoconf/automake flags apply, most commonly:

- `--prefix=/usr` (or wherever you want the theme installed; default is
  usually `/usr/local`)
- `--datadir=...` if you need to override the data directory used for
  `$(datadir)/themes`, `$(datadir)/icons`, etc.

Example matching a typical OpenIndiana install:

```sh
./configure --prefix=/usr
```

### `make`

Builds:
- `gtk-engine/gtk-2.0/libnimbus.la` — the compiled GTK2 theme engine
  (`enginedir = $(libdir)/gtk-2.0/$(GTK2_VERSION)/engines`).
- `gtk-engine/images/images.h` — a generated C header embedding the GTK2
  engine's PNG pixel data (via `gdk-pixbuf-csource`), used by the engine at
  compile time (not installed itself — it's a `BUILT_SOURCES`/`CLEANFILES`
  intermediate).
- The various `.theme` files (top-level `index.theme`,
  `dark-index.theme`, `light-index.theme`, and `icons/index.theme`) from
  their `.theme.in` sources via the intltool theme rule.

The GTK3 and Metacity/icon "themes" themselves are just data files (CSS,
PNGs, XML) — nothing is compiled for those beyond intltool merging the
`.theme.in` templates.

## 3. Installation (`make install`)

Running `make install` (optionally with `DESTDIR=...` for staged installs)
installs, in one pass:

### Top level (`Makefile.am`)
- `index.theme`, `dark-index.theme`, `light-index.theme` are installed as
  `index.theme` into three separate MATE/GNOME meta-theme directories:
  - `$(datadir)/themes/nimbus/index.theme` (via automake's normal
    `theme_DATA` install, `themedir = $(datadir)/themes/$(PACKAGE)/`)
  - `$(datadir)/themes/dark-nimbus/index.theme` (via the
    `install-data-local` rule, copying `dark-index.theme` there)
  - `$(datadir)/themes/light-nimbus/index.theme` (same, from
    `light-index.theme`)
  Each meta-theme's `index.theme` declares its own `GtkTheme=`,
  `IconTheme=nimbus`, and `MetacityTheme=` (see below), so "Nimbus",
  "Dark Nimbus" and "Light Nimbus" show up as three distinct, selectable
  MATE Appearance themes, all sharing the one `nimbus` icon theme and
  `DMZ-White` cursor theme.

### GTK2 engine and data (`gtk-engine/`, `gtk-engine/gtk-2.0/`)
- `libnimbus.la` is installed to `$(libdir)/gtk-2.0/$(GTK2_VERSION)/engines/`.
- `gtk-engine/gtk-2.0/Makefile.am`'s `theme_DATA` (the `gtkrc`, `iconrc`,
  and every stock icon PNG used by the GTK2 engine) is installed normally
  to `$(datadir)/themes/nimbus/gtk-2.0/`.
- Its `install-data-local` rule then builds the **dark** and **light**
  variants by symlinking every file in `theme_DATA` from
  `$(datadir)/themes/{dark,light}-nimbus/gtk-2.0/` back to
  `../../nimbus/gtk-2.0/<file>`, and finally overwrites just the `gtkrc`
  symlink in each with a real copy of `dark-gtkrc` / `light-gtkrc`
  respectively (so dark/light share all icons/pixmaps with the base theme
  but get their own `gtkrc` color scheme).

### GTK3 data (`gtk-engine/gtk-3.0/`, `.../apps/`, `.../assets/`)
- Same pattern as GTK2, but entirely symlink-based (no separate
  dark/light `gtkrc`-equivalent copy step): `gtk-widgets-assets.css`,
  `gtk-widgets.css`, `gtk.css`, `settings.ini`, `thumbnail.png` land in
  `$(datadir)/themes/nimbus/gtk-3.0/`, then `dark-nimbus/gtk-3.0/` and
  `light-nimbus/gtk-3.0/` are populated entirely with symlinks back to the
  base `nimbus/gtk-3.0/` copies.
- `gtk-engine/gtk-3.0/apps/*.css` (per-app overrides: `budgie.css`,
  `unity.css`, `desktop.css`, `synaptic.css`, `libreoffice.css`,
  `mate.css`, `gnome-flashback.css`, `gnome-terminal.css`) similarly land
  in `.../gtk-3.0/apps/` under all three theme trees, dark/light again
  being symlinks to the base.
- `gtk-engine/gtk-3.0/assets/*.png` (checkbox/radio/scrollbar bitmaps)
  land in `.../gtk-3.0/assets/` the same way.

### Metacity window manager theme (`metacity/`)
- `metacity-theme-1.xml` → `$(datadir)/themes/nimbus/metacity-1/`
- `dark-metacity-theme-1.xml` → installed (real copy, renamed) as
  `$(datadir)/themes/dark-nimbus/metacity-1/metacity-theme-1.xml`
- `light-metacity-theme-1.xml` → same, into
  `$(datadir)/themes/light-nimbus/metacity-1/metacity-theme-1.xml`
- All of the button/frame PNGs (`THEME_IMAGES`) are installed as real files
  under `nimbus/metacity-1/`, then symlinked from the `dark-nimbus` and
  `light-nimbus` metacity-1 directories.

### Icon theme (`icons/`)
- `icons/index.theme` → `$(datadir)/icons/nimbus/index.theme`.
- Every `icons/<size>/<context>/` leaf directory (e.g.
  `icons/48x48/actions/`) installs its `icons_DATA` PNGs to
  `$(datadir)/icons/nimbus/<size>/<context>/`, then runs
  `icon-name-mapping` (`$(ICONMAP)`) against `icons/my-mapping.xml` to
  generate the legacy/GNOME icon-name symlink aliases for that
  size/context, using each leaf `install-data-local: install-iconsDATA`
  rule.
- Sizes covered: 12x12, 16x16, 20x20, 24x24, 32x32, 36x36, 48x48, 72x72,
  96x96, 192x192; contexts vary per size (actions, apps, categories,
  devices, emblems, mimetypes, places, status, animations — not every
  size has every context).

In short: `make install` gives you a full **Nimbus** icon theme, a
**Nimbus**/**Dark Nimbus**/**Light Nimbus** trio of GTK2 engine themes, a
matching GTK3 CSS theme trio, and a matching Metacity WM theme trio, all
registered as MATE/GNOME meta-themes via their `index.theme` files.

## 4. Uninstallation

Running `make uninstall` invokes automake's generated rules for every
`*_DATA`/`*_LTLIBRARIES` variable (`theme_DATA`, `icons_DATA`,
`apps_DATA`, `assets_DATA`, `engine_LTLIBRARIES`, etc.) across all
subdirectories — this removes the files automake knows it installed via
those variables.

**However, on this branch `uninstall-local` hooks only exist in some
subdirectories, not all.** Concretely:

- `metacity/Makefile.am` **does** define an `uninstall-local` target,
  which explicitly `rm -Rf`s the `metacity-1` theme subdirectory from the
  `nimbus`, `dark-nimbus`, and `light-nimbus` theme trees.
- Every leaf `icons/<size>/<context>/Makefile.am` **does** define an
  `uninstall-local` target that `rm -Rf`s its own
  `$(themedir)/<size>/<context>` directory (cleaning up the
  `icon-name-mapping`-generated symlink aliases, which aren't tracked by
  any automake `*_DATA` variable).
- **The top-level `Makefile.am` and every `gtk-engine/**/Makefile.am`
  (`gtk-engine/gtk-2.0`, `gtk-engine/gtk-3.0`,
  `gtk-engine/gtk-3.0/apps`, `gtk-engine/gtk-3.0/assets`) define
  `install-data-local` but have NO corresponding `uninstall-local`.**

That means `make uninstall` will remove the base `nimbus` theme's own
files (the ones automake tracks directly via `theme_DATA`/`apps_DATA`/
`assets_DATA` and the compiled `libnimbus.la` engine), but it will
**leave behind**, orphaned on disk:

- `$(datadir)/themes/dark-nimbus/index.theme` and
  `$(datadir)/themes/light-nimbus/index.theme` (and the now-empty-ish
  `dark-nimbus`/`light-nimbus` top-level theme directories themselves).
- All of the dark/light GTK2 `gtk-2.0` symlinks/gtkrc copies under
  `$(datadir)/themes/{dark,light}-nimbus/gtk-2.0/`.
- All of the dark/light GTK3 symlinks under
  `$(datadir)/themes/{dark,light}-nimbus/gtk-3.0/` (including its `apps/`
  and `assets/` subdirectories).

If you need a fully clean uninstall on this branch, you currently have to
remove those leftover dark/light GTK2 and GTK3 directories by hand after
`make uninstall`, e.g.:

```sh
sudo rm -rf "$DESTDIR$prefix/share/themes/dark-nimbus" \
            "$DESTDIR$prefix/share/themes/light-nimbus"
```

(adjusting for whatever `--prefix`/`DESTDIR` you configured/installed
with). This is a real gap in the current Makefile.am hooks, not an
oversight in this document — the `metacity` and `icons` directories were
evidently updated with proper `uninstall-local` cleanup at some point, but
the equivalent hooks were never added to the top-level and `gtk-engine`
`Makefile.am` files.

## 5. Activating the Theme

### MATE (recommended path on OpenIndiana)

Use MATE's Appearance preferences (`mate-appearance-properties`), or
directly via `gsettings`:

```sh
# GTK3/widget theme (choose one): nimbus, dark-nimbus, or light-nimbus
gsettings set org.mate.interface gtk-theme 'nimbus'

# Metacity window manager theme (matching name)
gsettings set org.mate.Marco.general theme 'nimbus'

# Icon theme (shared by all three variants)
gsettings set org.mate.interface icon-theme 'nimbus'
```

Or select the combined meta-theme (which sets GTK/icon/Metacity/cursor
together per `index.theme`) via the "Theme" tab in MATE Appearance,
choosing "Nimbus", "Dark Nimbus", or "Light Nimbus".

### GTK2-only applications

GTK2 apps pick up the theme via `gtkrc` lookup once the GTK2 theme name is
selected (e.g. through `~/.gtkrc-2.0` referencing
`include "/usr/share/themes/nimbus/gtk-2.0/gtkrc"`, or automatically once
MATE's `gtk-theme` gsetting/`GTK2_RC_FILES` mechanism points at it).

### GTK3-only / non-MATE environments

```sh
gsettings set org.gnome.desktop.interface gtk-theme 'nimbus'
gsettings set org.gnome.desktop.interface icon-theme 'nimbus'
```

or set `GTK_THEME=nimbus` (or `dark-nimbus`/`light-nimbus`) in the
environment before launching a GTK3 app.

### Verifying the theme is applied

- Run `gtk-demo` (GTK2) or `gtk3-demo` (GTK3) and visually confirm widget
  styling — the top-level `README` specifically calls out checking
  `/usr/demo/jds/bin/gtk-demo` and `/usr/demo/jds/bin/gtk3-demo` on
  OpenIndiana after any theme change, plus the general MATE desktop
  appearance.
- Confirm the active settings:
  ```sh
  gsettings get org.mate.interface gtk-theme
  gsettings get org.mate.interface icon-theme
  gsettings get org.mate.Marco.general theme
  ```
- Confirm the files landed where expected:
  ```sh
  ls "$prefix/share/themes/nimbus" "$prefix/share/themes/dark-nimbus" \
     "$prefix/share/themes/light-nimbus"
  ls "$prefix/share/icons/nimbus"
  ```

## 6. Caveats from Existing Documentation

- Top-level `README`: this is "the default OpenIndiana theme"; after
  modifying it, check both `gtk-demo`/`gtk3-demo` rendering and the
  general MATE desktop appearance — and prefer building it through the
  [oi-userland Nimbus component](https://github.com/OpenIndiana/oi-userland/tree/oi/hipster/components/desktop/nimbus/)
  rather than this repo directly, if you're producing an OpenIndiana
  package.
- `gtk-engine/gtk-3.0/README`: the GTK3 CSS in that directory was
  originally imported from the B00merang Project's
  [Solaris-11](https://github.com/B00merang-Project/Solaris-11) theme (as
  of commit `b8f82dde4131da04a9879158fbea99dd35f277c4`), then relicensed
  dual GPLv3/LGPLv2 for use in OpenIndiana. Keep that provenance/license
  note in mind if modifying or redistributing the GTK3 CSS.
