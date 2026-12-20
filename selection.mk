include Makefile

.PHONY: selection
selection: $(BUILD)/tests/selection/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/selection/live" /suite/tests/contracts/live /suite/tests/private
