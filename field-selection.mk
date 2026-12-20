include Makefile

.PHONY: field-selection
field-selection: $(BUILD)/tests/field_selection/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/field-selection
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/field-selection" /output \
		--ro-bind "$(abspath $(BUILD))/tests/field_selection/live" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private
