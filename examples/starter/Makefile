# make            the program, in build/
# make run        and start it
# make quick      its test, without a display and with an empty home
# make picture    the window as build/window.png, also without a display
# make install    below DESTDIR and PREFIX
# make package    build/package: a source archive and the PKGBUILD for it
# The name and the version stand in src/about.fsc, the library in lopix.lock.
include lopix.lock
FICSH_ROOT ?= $(HOME)/Desktop/FicshScript
FICSHC ?= $(if $(wildcard $(FICSH_ROOT)/build/ficshc),$(FICSH_ROOT)/build/ficshc,ficshc)
LOPIX_LIBS_REPO ?= ../lopix-libs
PREFIX ?= /usr/local
FLAGS ?= -O2 --memory=fast
AUDIT := --mem-warnings-as-errors --mem-strict-static -Wmem-unchecked-alloc

about = $(shell sed -n 's/^const $1 = "\(.*\)"$$/\1/p' src/about.fsc)
ID := $(call about,ID)
NAME := $(call about,NAME)
SUMMARY := $(call about,SUMMARY)
PROGRAM := $(call about,PROGRAM)
VERSION := $(call about,VERSION)
CATEGORY := $(call about,CATEGORY)

# A source archive has the library in lib. Else it is that commit of the repository.
LIBS := $(if $(wildcard lib/src),lib,build/lopix-$(LOPIX_LIBS_REV)/lib)
COMPILE = $(FICSHC) -I src -I $(LIBS)/src -I $(FICSH_ROOT) $(FLAGS) $(AUDIT)
SOURCES := $(wildcard src/*.fsc) $(LIBS)/src Makefile
ENTRY := build/$(ID).desktop
# @NAME@ in a file of data becomes the name, and so on.
filled = $(subst @CATEGORY@,$(CATEGORY),$(subst @VERSION@,$(VERSION),$(subst @PROGRAM@,$(PROGRAM),$(subst \
	@SUMMARY@,$(SUMMARY),$(subst @NAME@,$(NAME),$(subst @ID@,$(ID),$(file <$1)))))))

.PHONY: all run quick picture install package clean
all: build/$(PROGRAM) $(ENTRY)
run: build/$(PROGRAM)
	build/$(PROGRAM)

build/lopix-$(LOPIX_LIBS_REV)/lib/src:
	$(if $(wildcard $(LOPIX_LIBS_REPO)),,$(error No lopix-libs at $(LOPIX_LIBS_REPO). Say where: make LOPIX_LIBS_REPO=/path/to/lopix-libs))
	mkdir -p build/lopix-$(LOPIX_LIBS_REV)
	git -C $(LOPIX_LIBS_REPO) archive --prefix=lib/ --output=$(abspath build)/lopix.tar $(LOPIX_LIBS_REV) src LICENSE NOTICE
	tar -xmf build/lopix.tar -C build/lopix-$(LOPIX_LIBS_REV)
	rm build/lopix.tar
build:
	mkdir -p build
build/$(PROGRAM): $(SOURCES) | build
	$(COMPILE) src/main.fsc -o $@
build/quick: $(SOURCES) $(wildcard tests/*.fsc) | build
	$(COMPILE) -I tests tests/run.fsc -o $@
$(ENTRY): data/app.desktop.in src/about.fsc Makefile | build
	$(file >$@,$(call filled,$<))
	desktop-file-validate $@

# No display, no network and none of your files.
ISOLATE = bwrap --die-with-parent --unshare-all --clearenv --ro-bind /usr /usr --ro-bind /etc /etc \
	--ro-bind /lib /lib --ro-bind /lib64 /lib64 --dev /dev --proc /proc --tmpfs /tmp \
	--dir /tmp/home --setenv HOME /tmp/home --bind $(abspath build) /build --chdir /tmp/home /usr/bin/timeout 30
quick: build/quick
	$(ISOLATE) /build/quick
	@echo "PASS $(PROGRAM)"
picture: build/quick
	$(ISOLATE) /build/quick /build/window.png

install: all
	install -Dm644 -t $(DESTDIR)$(PREFIX)/share/licenses/$(PROGRAM) LICENSE
	install -Dm644 -t $(DESTDIR)$(PREFIX)/share/licenses/$(PROGRAM)/lopix-libs $(LIBS)/LICENSE $(LIBS)/NOTICE
	install -Dm755 build/$(PROGRAM) $(DESTDIR)$(PREFIX)/bin/$(PROGRAM)
	install -Dm644 $(ENTRY) $(DESTDIR)$(PREFIX)/share/applications/$(ID).desktop
	install -Dm644 data/icon.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/$(ID).svg

package: build/package/PKGBUILD
	tar -czf build/package/$(PROGRAM)-$(VERSION).tar.gz --sort=name --owner=0 --group=0 \
		--transform='s,^,$(PROGRAM)-$(VERSION)/,' LICENSE Makefile lopix.lock src tests data -C $(dir $(LIBS)) lib
build/package/PKGBUILD: data/PKGBUILD.in src/about.fsc Makefile $(LIBS)/src
	mkdir -p build/package
	$(MAKE) --no-print-directory fill FROM=$< TO=$@
.PHONY: fill
fill:
	@$(file >$(TO),$(call filled,$(FROM))):
clean:
	rm -rf build
