include Makefile

.PHONY: typography
typography: $(BUILD)/tests/typography/sheet $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/typography
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --ro-bind "$(abspath $(SERVER))" /server \
		--bind "$(abspath $(BUILD))/typography" /output \
		--ro-bind "$(abspath $(BUILD))/tests/typography/sheet" /suite/tests/contracts/live /suite/tests/private
