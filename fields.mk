include Makefile

.PHONY: fields
fields: $(BUILD)/tests/fields/gallery $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/fields
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/fields" /output \
		--ro-bind "$(abspath $(BUILD))/tests/fields/gallery" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private
