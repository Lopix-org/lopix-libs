include Makefile

.PHONY: sheet
$(BUILD)/tests/sheet/live: COMPILE += -I tests
$(BUILD)/tests/sheet/live: $(wildcard examples/sheet/*.fsc tests/sheet/*.fsc) sheet.mk
sheet: $(BUILD)/tests/sheet/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/sheet
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/sheet" /output \
		--ro-bind "$(abspath $(BUILD))/tests/sheet/live" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private
