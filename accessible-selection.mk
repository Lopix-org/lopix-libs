include keyed-access.mk
AX_PROGRAMS := tests/accessible_selection/panel tests/accessible_selection/observer tests/accessible_selection/peer
$(BUILD)/tests/accessible_selection/observer $(BUILD)/tests/accessible_selection/peer: tests/keyed_access/reader.fsc
.PHONY: accessible-selection $(addprefix check-,$(AX_PROGRAMS))
$(addprefix check-,$(AX_PROGRAMS)): check-%: %.fsc
	$(COMPILE) --check $<
accessible-selection: $(addprefix check-,$(AX_PROGRAMS)) $(addprefix $(BUILD)/,$(AX_PROGRAMS)) $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/accessible_selection" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private
