include Makefile

.PHONY: icons
icons: $(BUILD)/tests/icons/sheet $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/icons
	$(ISOLATE) --chdir /tmp/home --bind "$(abspath $(BUILD))/icons" /output \
		--ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/icons/sheet" /suite/tests/contracts/live /suite/tests/private
