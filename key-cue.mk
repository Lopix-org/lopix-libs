include keyed-access.mk
.DEFAULT_GOAL := key-cue
CUE_PROGRAMS := tests/key_cue/panel tests/key_cue/observer
$(BUILD)/tests/key_cue/observer: tests/keyed_access/reader.fsc
.PHONY: key-cue $(addprefix check-,$(CUE_PROGRAMS))
$(addprefix check-,$(CUE_PROGRAMS)): check-%: %.fsc
	$(COMPILE) --check $<
key-cue: $(addprefix check-,$(CUE_PROGRAMS)) $(addprefix $(BUILD)/,$(CUE_PROGRAMS)) $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/key_cue" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private
