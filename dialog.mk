include Makefile

$(BUILD)/tests/dialog/live: COMPILE += -I tests
$(BUILD)/tests/dialog/live: tests/gallery_runner/frame.fsc

.PHONY: dialog
dialog: $(BUILD)/tests/dialog/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/dialog
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 --ro-bind "$(abspath $(SERVER))" /server \
		--bind "$(abspath $(BUILD))/dialog" /output \
		--ro-bind "$(abspath $(BUILD))/tests/dialog/live" /suite/tests/contracts/live /usr/bin/dbus-run-session -- /suite/tests/private
