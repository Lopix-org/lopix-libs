include Makefile

$(BUILD)/tests/popup_owner/live: COMPILE += -I tests
$(BUILD)/tests/popup_owner/live: tests/gallery_runner/frame.fsc

.PHONY: popup-owner
popup-owner: $(BUILD)/tests/popup_owner/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/popup-owner
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --ro-bind "$(abspath $(SERVER))" /server \
		--bind "$(abspath $(BUILD))/popup-owner" /output \
		--ro-bind "$(abspath $(BUILD))/tests/popup_owner/live" /suite/tests/contracts/live /suite/tests/private
