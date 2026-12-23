# Menu roles, checks, shortcuts and submenus through private libatspi.
include access.mk
COMPILE += -I tests
MENU_READERS := tests/menu_access/panel tests/menu_access/observer
$(BUILD)/tests/menu_access/panel: tests/menu_gallery/page.fsc
$(BUILD)/tests/menu_access/observer: tests/keyed_access/reader.fsc

.PHONY: menu-access
.DEFAULT_GOAL := menu-access
menu-access: $(addprefix $(BUILD)/,$(MENU_READERS)) $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --setenv PATH /usr/bin --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/menu_access" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private
