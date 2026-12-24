include Makefile

.PHONY: setups check-tests/setups/live
setups: check-tests/setups/live $(BUILD)/tests/setups/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv LOPIX_TWO_DISPLAYS 1 --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind $(abspath $(BUILD))/tests/setups/live /suite/tests/contracts/live /suite/tests/private

check-tests/setups/live:
	$(COMPILE) --check tests/setups/live.fsc
