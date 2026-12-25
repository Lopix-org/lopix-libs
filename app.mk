# The application kit on a private desktop with a real window manager.
#   make -f app.mk app-sonic
#   make -f app.mk app-lopix WM=/path/to/lopix-wm
include Makefile

WM ?= ../lopix-desktop/build/lopix-wm
NOTE := $(BUILD)/examples/note
DESKTOP := $(BUILD)/tests/app/desktop
HELD := $(BUILD)/tests/app/held
$(DESKTOP): COMPILE += -I tests
$(DESKTOP): tests/keyed_access/reader.fsc tests/app/portal_mock.fsc
.PHONY: app-lopix app-sonic
app-lopix: EXTRA = --ro-bind "$(abspath $(WM))" /wm
app-lopix app-sonic: app-%: $(NOTE) $(DESKTOP) $(HELD)
	mkdir -p build/app/$*
	timeout -k 3s 90s $(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 \
		--setenv QT_QPA_PLATFORM xcb --setenv LIBGL_ALWAYS_SOFTWARE 1 --perms 1777 --dir /tmp/.X11-unix \
		--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime $(EXTRA) \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath build/app/$*)" /output \
		/usr/bin/dbus-run-session -- /suite/tests/app/desktop $*
