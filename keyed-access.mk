include access.mk
COMPILE += -I tests
$(BUILD)/tests/keyed_access/observer: tests/keyed_access/reader.fsc
KEYED_PROGRAMS := tests/keyed_access/panel tests/keyed_access/observer
.PHONY: keyed-access $(addprefix check-,$(KEYED_PROGRAMS))
$(addprefix check-,$(KEYED_PROGRAMS)): check-%: %.fsc
	$(COMPILE) --check $<
keyed-access: $(addprefix check-,$(KEYED_PROGRAMS)) $(addprefix $(BUILD)/,$(KEYED_PROGRAMS)) $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/keyed_access" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private
