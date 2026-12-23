# The shared theme's state sheet: both themes, high contrast, four scales.
include Makefile

.PHONY: theme-sheet
theme-sheet: $(BUILD)/tests/theme/sheet
	mkdir -p $(BUILD)/theme
	$(ISOLATE) --bind "$(abspath $(BUILD))/theme" /output --chdir /output /suite/tests/theme/sheet
