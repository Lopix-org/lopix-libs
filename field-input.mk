include Makefile

.PHONY: field-input
field-input: $(BUILD)/tests/field_input/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/field-input
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/field-input" /output \
		--ro-bind "$(abspath $(BUILD))/tests/field_input/live" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private
