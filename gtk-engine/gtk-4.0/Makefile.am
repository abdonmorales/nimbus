SUBDIRS = assets

themedir = $(datadir)/themes/$(PACKAGE)/gtk-4.0
darkthemedir = $(datadir)/themes/dark-$(PACKAGE)/gtk-4.0
lightthemedir = $(datadir)/themes/light-$(PACKAGE)/gtk-4.0
theme_DATA =	gtk-widgets-assets.css  \
		gtk-widgets.css  \
		gtk.css \
		settings.ini \
		thumbnail.png

# Optional libadwaita overrides live beside the GTK4 theme so the switcher can
# reference a stable installed path. They are not imported by gtk.css.
adwaitaoverridedir = $(themedir)
adwaitaoverride_DATA = adwaita-nimbus.css adwaita-nimbus-dark.css
adwaitaoverride_SCRIPTS = nimbus-adwaita-switch.sh

install-data-local:
	$(mkinstalldirs) $(DESTDIR)$(darkthemedir);
	for i in $(theme_DATA); do   \
	  (cd $(DESTDIR)$(darkthemedir) && ln -fs ../../$(PACKAGE)/gtk-4.0/$$i .)  \
	done
	$(mkinstalldirs) $(DESTDIR)$(lightthemedir);
	for i in $(theme_DATA); do   \
	  (cd $(DESTDIR)$(lightthemedir) && ln -fs ../../$(PACKAGE)/gtk-4.0/$$i .)  \
	done

uninstall-local:
	for i in $(theme_DATA); do \
	  rm -f $(DESTDIR)$(darkthemedir)/$$i $(DESTDIR)$(lightthemedir)/$$i; \
	done

# The adwaita-nimbus*.css files are user overrides, not files imported by the
# GTK theme. Install them in the Nimbus GTK4 directory, but do not mirror them
# into dark-/light-nimbus; the helper links the appropriate file into
# ~/.config/gtk-4.0/gtk.css.
EXTRA_DIST = $(theme_DATA) \
	adwaita-nimbus.css \
	adwaita-nimbus-dark.css \
	nimbus-adwaita-switch.sh
