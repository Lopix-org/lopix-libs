include Makefile

.PHONY: ui-state
ui-state: $(BUILD)/tests/ui_state/events
	$(ISOLATE) --chdir /tmp/home /suite/tests/ui_state/events
