include Makefile

.PHONY: roles roles-test roles-live
roles: roles-test roles-live
roles-test: $(BUILD)/tests/roles/values
	$(ISOLATE) /suite/tests/roles/values
roles-live: $(BUILD)/tests/roles/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --ro-bind "$(abspath $(SERVER))" /server \
		--bind "$(abspath $(BUILD))" /output \
		--ro-bind "$(abspath $(BUILD))/tests/roles/live" /suite/tests/contracts/live /suite/tests/private
