include Makefile

.PHONY: command-cues
command-cues: $(BUILD)/tests/command_cues/gallery $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/command-cues
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/command-cues" /output \
		--ro-bind "$(abspath $(BUILD))/tests/command_cues/gallery" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private
