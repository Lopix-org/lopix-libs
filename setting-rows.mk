# Settings rows: the concept's Taskbar and Appearance pages, states and input.
include Makefile
COMPILE += -I tests

SETTING_ROW_PROGRAMS := examples/setting_rows_gallery tests/setting_rows/unit
$(addprefix $(BUILD)/,$(SETTING_ROW_PROGRAMS)): examples/setting_pages.fsc
.PHONY: setting-rows setting-rows-gallery setting-rows-unit
setting-rows-gallery: $(BUILD)/examples/setting_rows_gallery
	mkdir -p $(BUILD)/setting-rows
	$(ISOLATE) --setenv LANG C.UTF-8 --bind "$(abspath $(BUILD))/setting-rows" /output --chdir /output /suite/examples/setting_rows_gallery

setting-rows-unit: $(BUILD)/tests/setting_rows/unit
	$(ISOLATE) --setenv LANG C.UTF-8 /suite/tests/setting_rows/unit

setting-rows: setting-rows-gallery setting-rows-unit
