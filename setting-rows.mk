# Settings rows: the concept's Taskbar and Appearance pages, states and input.
include keyed-access.mk

SETTING_ROW_PROGRAMS := examples/setting_rows_gallery tests/setting_rows/unit tests/setting_rows/panel
$(addprefix $(BUILD)/,$(SETTING_ROW_PROGRAMS)): examples/setting_pages.fsc
$(BUILD)/tests/setting_rows/observer: tests/keyed_access/reader.fsc
.PHONY: setting-rows setting-rows-gallery setting-rows-unit setting-rows-access
setting-rows-gallery: $(BUILD)/examples/setting_rows_gallery
	mkdir -p $(BUILD)/setting-rows
	$(ISOLATE) --setenv LANG C.UTF-8 --bind "$(abspath $(BUILD))/setting-rows" /output --chdir /output /suite/examples/setting_rows_gallery

setting-rows-unit: $(BUILD)/tests/setting_rows/unit
	$(ISOLATE) --setenv LANG C.UTF-8 /suite/tests/setting_rows/unit

setting-rows-access: $(addprefix $(BUILD)/tests/,setting_rows/panel setting_rows/observer access/run private contracts/live)
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/setting_rows" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private

setting-rows: setting-rows-gallery setting-rows-unit setting-rows-access
