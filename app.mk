# The application kit on a private desktop with a real window manager.
#   make -f app.mk app-sonic
#   make -f app.mk app-lopix WM=/path/to/lopix-wm
# Only the panels of examples/browse.fsc, while working on them: add PART=panels. PART=fields
# is examples/address.fsc.
include Makefile

WM ?= ../lopix-desktop/build/lopix-wm
# Any compositing manager for X11 that works without a graphics card. Without it the
# checks of shadows say that they were skipped.
COMPOSITOR ?= ../lopix-composite/build/lopix-composite
STARTER := $(BUILD)/examples/starter/src/main
$(STARTER): COMPILE += -I examples/starter/src
$(STARTER): $(wildcard examples/starter/src/*.fsc)
NOTE := $(BUILD)/examples/note $(BUILD)/examples/text $(BUILD)/examples/shelf $(BUILD)/examples/folder $(BUILD)/examples/layouts $(BUILD)/examples/pictures $(BUILD)/examples/browse $(BUILD)/examples/address $(BUILD)/examples/drafts $(STARTER) $(BUILD)/tests/app/gtk $(BUILD)/tests/portal_client/fixture
DESKTOP := $(BUILD)/tests/app/desktop
HELD := $(BUILD)/tests/app/held
$(DESKTOP): COMPILE += -I tests
$(DESKTOP): tests/keyed_access/reader.fsc tests/app/portal_mock.fsc tests/app/shared.fsc tests/app/folder.fsc tests/app/pictures.fsc tests/app/open_again.fsc tests/app/window_parts.fsc tests/app/panels.fsc tests/app/fields.fsc tests/app/narrow.fsc tests/app/starter.fsc
# With examples/folder.fsc instead: a list of 100000 files, and files copied to and
# from a program of GTK 3 and Dolphin.
#   make -f app.mk folder-sonic
# With examples/pictures.fsc: zoom, full screen, slider, and pictures copied to and
# from a program of GTK 3.
#   make -f app.mk pictures-sonic
# With examples/drafts.fsc: killed and started again, and a logout by KDE's own
# session manager.
#   make -f app.mk again-sonic
.PHONY: app-lopix app-sonic folder-lopix folder-sonic pictures-lopix pictures-sonic again-lopix again-sonic
app-lopix folder-lopix pictures-lopix again-lopix: EXTRA += --ro-bind "$(abspath $(WM))" /wm
ifneq ($(wildcard $(COMPOSITOR)),)
EXTRA += --ro-bind "$(abspath $(COMPOSITOR))" /compositor
endif
SYSTEM = $(lastword $(subst -, ,$@))
app-lopix app-sonic folder-lopix folder-sonic pictures-lopix pictures-sonic again-lopix again-sonic: $(NOTE) $(DESKTOP) $(HELD)
	mkdir -p build/app/$(SYSTEM)
	timeout -k 3s 150s $(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 \
		--setenv QT_QPA_PLATFORM xcb --setenv LIBGL_ALWAYS_SOFTWARE 1 --perms 1777 --dir /tmp/.X11-unix --perms 1777 --dir /tmp/.ICE-unix \
		--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime $(EXTRA) --ro-bind "$(abspath tests/pictures/files)" /pictures \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath build/app/$(SYSTEM))" /output \
		/usr/bin/dbus-run-session -- /suite/tests/app/desktop $(SYSTEM) $(filter folder pictures again,$(subst -, ,$@)) $(PART)
# How long a text of 10 MB takes from a key to a finished frame.
.PHONY: text-measure
text-measure: $(addprefix text-measure-,1 2 3 4)
text-measure-%: $(BUILD)/tests/text_area/measure
	@timeout -k 3s 70s $(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --perms 1777 --dir /tmp/.X11-unix \
		--setenv LIBGL_ALWAYS_SOFTWARE 1 --ro-bind "$(abspath $(SERVER))" /server /suite/tests/text_area/measure $*
# The same for 100000 rows: open, scroll, to the end, select all, copy.
.PHONY: long-measure
long-measure: $(addprefix long-measure-,1 2 3)
long-measure-%: $(BUILD)/tests/long_list/measure
	@timeout -k 3s 70s $(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --perms 1777 --dir /tmp/.X11-unix \
		--setenv LIBGL_ALWAYS_SOFTWARE 1 --ro-bind "$(abspath $(SERVER))" /server /suite/tests/long_list/measure $*
# The same for a picture of 100 megapixels: open, sharp, drag, wheel, and the memory.
.PHONY: pictures-measure
pictures-measure: $(addprefix pictures-measure-,1 2)
pictures-measure-%: $(BUILD)/tests/pictures/measure
	@timeout -k 3s 70s $(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --perms 1777 --dir /tmp/.X11-unix \
		--setenv LIBGL_ALWAYS_SOFTWARE 1 --ro-bind "$(abspath $(SERVER))" /server /suite/tests/pictures/measure $*
# Movements on a server with a compositor, and what one picture of them costs. Pictures
# go to build/app/motion, one folder for each part.
.PHONY: motion-live
motion-live: $(addprefix motion-live-,1 2 3 4 5 6)
$(BUILD)/tests/motion/live: COMPILE += -I tests
motion-live-%: $(BUILD)/tests/motion/live
	@mkdir -p build/app/motion/$*
	@timeout -k 3s 30s $(ISOLATE) --unsetenv LOPIX_APP_MOTION --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 --perms 1777 --dir /tmp/.X11-unix \
		--setenv LIBGL_ALWAYS_SOFTWARE 1 --ro-bind "$(abspath $(SERVER))" /server --ro-bind "$(abspath $(COMPOSITOR))" /compositor \
		--bind "$(abspath build/app/motion/$*)" /output /suite/tests/motion/live $*
