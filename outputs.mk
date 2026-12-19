include Makefile

.PHONY: outputs check-tests/outputs/live
outputs: check-tests/outputs/live $(BUILD)/tests/outputs/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind $(abspath $(BUILD))/tests/outputs/live /suite/tests/contracts/live /suite/tests/private

check-tests/outputs/live:
	$(COMPILE) --check tests/outputs/live.fsc
