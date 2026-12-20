include Makefile

.PHONY: commands
commands: $(BUILD)/tests/commands/gallery $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/commands
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --ro-bind "$(abspath $(SERVER))" /server \
		--bind "$(abspath $(BUILD))/commands" /output \
		--ro-bind "$(abspath $(BUILD))/tests/commands/gallery" /suite/tests/contracts/live /suite/tests/private
