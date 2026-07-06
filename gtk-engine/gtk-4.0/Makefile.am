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

# The adwaita-nimbus*.css files are not theme sheets - they are the user
# overrides that recolour libadwaita apps (install one as
# ~/.config/gtk-4.0/gtk.css; light + dark variants), plus a helper that points
# the symlink at the right one for the session colour-scheme. Ship them in the
# tarball but do not symlink them into the theme dir.
EXTRA_DIST = $(theme_DATA) \
	adwaita-nimbus.css \
	adwaita-nimbus-dark.css \
	nimbus-adwaita-switch.sh
