# The protocols behind the shared parts: drag and drop, and the desktop portal.
#   make -f shared.mk xdnd
#   make -f shared.mk xdnd-composite COMPOSITE=/path/to/lopix-composite
#   make -f shared.mk portal-client
include Makefile
COMPILE += -I tests

SANDBOX = $(ISOLATE) --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 \
	--setenv DISPLAY :91 --setenv XAUTHORITY /tmp/auth --perms 1777 --dir /tmp/.X11-unix \
	--ro-bind "$(abspath $(SERVER))" /server --chdir /tmp
XDND := $(BUILD)/tests/xdnd/run
PORTAL := $(BUILD)/tests/portal_client/run $(BUILD)/tests/portal_client/fixture
.PHONY: xdnd xdnd-composite portal-client
xdnd: $(XDND)
	$(SANDBOX) /usr/bin/timeout 60 /suite/tests/xdnd/run
xdnd-composite: $(XDND)
	$(SANDBOX) --ro-bind "$(abspath $(COMPOSITE))" /composite /usr/bin/timeout 60 /suite/tests/xdnd/run composite
# Without the portal of this computer, which the bus would start.
portal-client: SANDBOX += --setenv XDG_DATA_HOME /tmp/home/.local/share $(foreach file,$(wildcard /usr/share/dbus-1/services/org.freedesktop.portal.Desktop.service),--ro-bind /dev/null $(file))
portal-client: $(PORTAL)
	$(SANDBOX) /usr/bin/timeout 60 /usr/bin/dbus-run-session -- /suite/tests/portal_client/run
