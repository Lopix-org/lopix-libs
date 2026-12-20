include Makefile

.PHONY: icons icons-imports
icons-imports:
	$(COMPILE) -I tests --check tests/icons/imports.fsc

icons: icons-imports $(BUILD)/tests/icons/sheet $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/icons
	$(ISOLATE) --chdir /tmp/home --bind "$(abspath $(BUILD))/icons" /output \
		--ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/icons/sheet" /suite/tests/contracts/live /suite/tests/private
