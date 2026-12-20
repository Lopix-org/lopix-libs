include Makefile

$(BUILD)/tests/menu/live: COMPILE += -I tests
$(BUILD)/tests/menu/live: tests/gallery_runner/frame.fsc

.PHONY: menu
menu: $(BUILD)/tests/menu/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/menu
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --ro-bind "$(abspath $(SERVER))" /server \
		--bind "$(abspath $(BUILD))/menu" /output \
		--ro-bind "$(abspath $(BUILD))/tests/menu/live" /suite/tests/contracts/live --setenv PATH /usr/bin /usr/bin/dbus-run-session -- /suite/tests/private
