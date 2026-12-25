# The shared theme's state sheet: both themes, high contrast, four scales.
include Makefile

.PHONY: theme-sheet
theme-sheet: $(BUILD)/tests/theme/sheet
	mkdir -p $(BUILD)/theme
	$(ISOLATE) --bind "$(abspath $(BUILD))/theme" /output --chdir /output /suite/tests/theme/sheet

# Two windows with looks of their own and the round corners of a surface, as pixels on the
# isolated software X server. Pictures go to build/window-look.
#   make -f theme.mk window-look
.PHONY: window-look
$(BUILD)/tests/theme/live: COMPILE += -I tests
window-look: $(BUILD)/tests/theme/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p build/window-look
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 \
		--setenv LOPIX_READER_CLIENT 1 --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath build/window-look)" /output \
		--ro-bind "$(abspath $(BUILD))/tests/theme/live" /suite/tests/contracts/live /suite/tests/private
