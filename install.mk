# Installs the library as source, for apps that are built against it:
#   make -f install.mk install PREFIX=/usr DESTDIR=/a/folder
# An app then compiles with -I /usr/share/lopix-libs/src. See docs/guide.md.
PREFIX ?= /usr/local
SHARE := $(DESTDIR)$(PREFIX)/share
.PHONY: install
install:
	mkdir -p $(SHARE)/lopix-libs $(SHARE)/doc/lopix-libs $(SHARE)/licenses/lopix-libs
	cp -R src VERSION LICENSE NOTICE manifest.toml $(SHARE)/lopix-libs/
	cp -R docs/guide.md examples $(SHARE)/doc/lopix-libs/
	cp LICENSE NOTICE $(SHARE)/licenses/lopix-libs/
	chmod -R u=rwX,go=rX $(SHARE)/lopix-libs $(SHARE)/doc/lopix-libs $(SHARE)/licenses/lopix-libs
