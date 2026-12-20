include Makefile

$(BUILD)/tests/combo/live: COMPILE += -I tests
$(BUILD)/tests/combo/live: tests/gallery_runner/frame.fsc

.PHONY: combo
combo: $(BUILD)/tests/combo/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/combo
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --ro-bind "$(abspath $(SERVER))" /server \
		--bind "$(abspath $(BUILD))/combo" /output \
		--ro-bind "$(abspath $(BUILD))/tests/combo/live" /suite/tests/contracts/live --setenv PATH /usr/bin /usr/bin/dbus-run-session -- /suite/tests/private
