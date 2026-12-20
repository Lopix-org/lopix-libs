include Makefile

.PHONY: field-states
field-states: $(BUILD)/tests/field_states/gallery $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/field-states
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/field-states" /output \
		--ro-bind "$(abspath $(BUILD))/tests/field_states/gallery" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private
