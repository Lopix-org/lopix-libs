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
# Notifications, the file manager and the kinds of files of the file window: an application
# of the kit on the isolated X server, with played services on a private bus.
#   make -f shared.mk outside
.PHONY: outside
outside: $(BUILD)/tests/outside/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 --setenv LOPIX_READER_CLIENT 1 \
		--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime --setenv XDG_DATA_HOME /tmp/home/.local/share \
		--tmpfs /usr/share/dbus-1/services --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/outside/live" /suite/tests/contracts/live /suite/tests/private
