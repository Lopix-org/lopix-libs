# The application kit on a private desktop with a real window manager.
#   make -f app.mk app-sonic
#   make -f app.mk app-lopix WM=/path/to/lopix-wm
include Makefile

WM ?= ../lopix-desktop/build/lopix-wm
NOTE := $(BUILD)/examples/note $(BUILD)/examples/text $(BUILD)/examples/shelf $(BUILD)/tests/app/gtk $(BUILD)/tests/portal_client/fixture
DESKTOP := $(BUILD)/tests/app/desktop
HELD := $(BUILD)/tests/app/held
$(DESKTOP): COMPILE += -I tests
$(DESKTOP): tests/keyed_access/reader.fsc tests/app/portal_mock.fsc tests/app/shared.fsc
.PHONY: app-lopix app-sonic
app-lopix: EXTRA = --ro-bind "$(abspath $(WM))" /wm
app-lopix app-sonic: app-%: $(NOTE) $(DESKTOP) $(HELD)
	mkdir -p build/app/$*
	timeout -k 3s 150s $(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 \
		--setenv QT_QPA_PLATFORM xcb --setenv LIBGL_ALWAYS_SOFTWARE 1 --perms 1777 --dir /tmp/.X11-unix \
		--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime $(EXTRA) \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath build/app/$*)" /output \
		/usr/bin/dbus-run-session -- /suite/tests/app/desktop $*
# How long a text of 10 MB takes from a key to a finished frame.
.PHONY: text-measure
text-measure: $(addprefix text-measure-,1 2 3 4)
text-measure-%: $(BUILD)/tests/text_area/measure
	@timeout -k 3s 70s $(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --perms 1777 --dir /tmp/.X11-unix \
		--setenv LIBGL_ALWAYS_SOFTWARE 1 --ro-bind "$(abspath $(SERVER))" /server /suite/tests/text_area/measure $*
