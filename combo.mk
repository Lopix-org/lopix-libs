include Makefile

# The dropdown: its page beside the concept with every way to use the list, then a
# real server.
$(BUILD)/tests/combo/live $(BUILD)/tests/combo/gallery: COMPILE += -I tests
$(BUILD)/tests/combo/live: tests/gallery_runner/frame.fsc
$(BUILD)/tests/combo/gallery: tests/combo/page.fsc tests/gallery_runner/app.fsc

.PHONY: combo combo-gallery
combo-gallery: $(BUILD)/tests/combo/gallery
	mkdir -p $(BUILD)/combo-gallery
	$(ISOLATE) --setenv LANG C.UTF-8 --bind "$(abspath $(BUILD))/combo-gallery" /output --chdir /output /suite/tests/combo/gallery

combo: combo-gallery $(BUILD)/tests/combo/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/combo
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --ro-bind "$(abspath $(SERVER))" /server \
		--bind "$(abspath $(BUILD))/combo" /output \
		--ro-bind "$(abspath $(BUILD))/tests/combo/live" /suite/tests/contracts/live --setenv PATH /usr/bin /usr/bin/dbus-run-session -- /suite/tests/private
