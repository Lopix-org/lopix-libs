include Makefile

.PHONY: icons icons-imports icons-gallery icons-spaces
icons-imports:
	$(COMPILE) -I tests --check tests/icons/imports.fsc

# Every icon at four sizes in both themes. Needs no display.
icons-gallery: $(BUILD)/tests/icons/gallery
	mkdir -p $(BUILD)/icons
	$(ISOLATE) --bind "$(abspath $(BUILD))/icons" /output --chdir /output /suite/tests/icons/gallery

# Only those for spaces and private windows, at 16, 18, 20 and 24.
icons-spaces: $(BUILD)/tests/icons/spaces
	mkdir -p $(BUILD)/icons
	$(ISOLATE) --bind "$(abspath $(BUILD))/icons" /output --chdir /output /suite/tests/icons/spaces

icons: icons-imports icons-gallery $(BUILD)/tests/icons/sheet $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/icons
	$(ISOLATE) --chdir /tmp/home --bind "$(abspath $(BUILD))/icons" /output \
		--ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/icons/sheet" /suite/tests/contracts/live /suite/tests/private
