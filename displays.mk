include Makefile

.PHONY: displays check-tests/displays/live
displays: check-tests/displays/live $(BUILD)/tests/displays/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind $(abspath $(BUILD))/tests/displays/live /suite/tests/contracts/live /suite/tests/private

check-tests/displays/live:
	$(COMPILE) --check tests/displays/live.fsc
