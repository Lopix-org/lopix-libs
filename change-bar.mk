# Settings bottom bar and dialogs: the concept's pictures, states, input and speech.
include keyed-access.mk

CHANGE_PROGRAMS := examples/change_gallery tests/change_bar/unit tests/change_bar/panel
$(addprefix $(BUILD)/,$(CHANGE_PROGRAMS)): examples/setting_pages.fsc examples/change_pages.fsc
$(BUILD)/tests/change_bar/observer: tests/keyed_access/reader.fsc
.PHONY: change-bar change-bar-gallery change-bar-unit change-bar-access
change-bar-gallery: $(BUILD)/examples/change_gallery
	mkdir -p $(BUILD)/change-bar
	$(ISOLATE) --setenv LANG C.UTF-8 --bind "$(abspath $(BUILD))/change-bar" /output --chdir /output /suite/examples/change_gallery

change-bar-unit: $(BUILD)/tests/change_bar/unit
	$(ISOLATE) --setenv LANG C.UTF-8 /suite/tests/change_bar/unit

change-bar-access: $(addprefix $(BUILD)/tests/,change_bar/panel change_bar/observer access/run private contracts/live)
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/change_bar" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private

change-bar: change-bar-gallery change-bar-unit change-bar-access
