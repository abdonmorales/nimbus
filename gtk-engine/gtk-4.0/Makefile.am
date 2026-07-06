SUBDIRS = assets

themedir = $(datadir)/themes/$(PACKAGE)/gtk-4.0
darkthemedir = $(datadir)/themes/dark-$(PACKAGE)/gtk-4.0
lightthemedir = $(datadir)/themes/light-$(PACKAGE)/gtk-4.0
theme_DATA =	gtk-widgets-assets.css  \
		gtk-widgets.css  \
		gtk.css \
		settings.ini \
		thumbnail.png

install-data-local:
	$(mkinstalldirs) $(DESTDIR)$(darkthemedir);
	for i in $(theme_DATA); do   \
	  (cd $(DESTDIR)$(darkthemedir) && ln -fs ../../$(PACKAGE)/gtk-4.0/$$i .)  \
	done
	$(mkinstalldirs) $(DESTDIR)$(lightthemedir);
	for i in $(theme_DATA); do   \
	  (cd $(DESTDIR)$(lightthemedir) && ln -fs ../../$(PACKAGE)/gtk-4.0/$$i .)  \
	done

# adwaita-nimbus.css is not a theme sheet - it is the user override that
# recolours libadwaita apps (install as ~/.config/gtk-4.0/gtk.css). Ship it
# in the tarball but do not symlink it into the theme dir.
EXTRA_DIST = $(theme_DATA) adwaita-nimbus.css
