include access.mk
COMPILE += -I tests
.PHONY: popup-bounds popup-100 popup-125
popup-bounds: popup-100 popup-125
popup-125: ISOLATE += --setenv POPUP_LARGE 1
$(BUILD)/tests/popup_bounds/panel: tests/popup_bounds/limits.fsc
$(BUILD)/tests/popup_bounds/observer: tests/keyed_access/reader.fsc
popup-100 popup-125: $(BUILD)/tests/popup_bounds/panel $(BUILD)/tests/popup_bounds/observer $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/popup
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --setenv PATH /usr/bin \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/popup" /output \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/popup_bounds" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private
