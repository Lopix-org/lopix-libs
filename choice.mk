include Makefile

.PHONY: choice
choice: $(BUILD)/tests/choice/gallery $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/choice
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/choice" /output \
		--ro-bind "$(abspath $(BUILD))/tests/choice/gallery" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private
