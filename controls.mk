include Makefile
COMPILE += -I tests
unexport AT_SPI_BUS_ADDRESS

CONTROLS_PROGRAMS := examples/controls_gallery tests/controls/unit tests/controls/access_panel tests/controls/access_observer tests/controls/access_run \
	tests/password/gallery tests/password/outside tests/message/gallery tests/message/live tests/message/panel tests/message/observer
.PHONY: password-gallery password-outside message-gallery message-access message-live controls-check controls-gallery controls-unit controls-access controls-test $(addprefix check-,$(CONTROLS_PROGRAMS))

$(addprefix check-,$(CONTROLS_PROGRAMS)): check-%: %.fsc
	$(COMPILE) --check $<

controls-check: $(addprefix check-,$(CONTROLS_PROGRAMS))

controls-gallery: $(BUILD)/examples/controls_gallery
	mkdir -p $(BUILD)/controls
	$(ISOLATE) --bind $(abspath $(BUILD))/controls /output --chdir /output /suite/examples/controls_gallery

# The password field in every state, compared with a normal field.
password-gallery: $(BUILD)/tests/password/gallery
	mkdir -p $(BUILD)/password
	$(ISOLATE) --bind $(abspath $(BUILD))/password /output --chdir /output /suite/tests/password/gallery

# A password that the field never holds: every edit, and a search of the memory.
password-outside: $(BUILD)/tests/password/outside
	$(ISOLATE) /suite/tests/password/outside

message-gallery: $(BUILD)/tests/message/gallery
	mkdir -p $(BUILD)/message
	$(ISOLATE) --bind $(abspath $(BUILD))/message /output --chdir /output /suite/tests/message/gallery

controls-unit: $(BUILD)/tests/controls/unit
	$(ISOLATE) /suite/tests/controls/unit

controls-access: $(BUILD)/tests/controls/access_panel $(BUILD)/tests/controls/access_observer $(BUILD)/tests/controls/access_run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/controls/access_run" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private

message-access: $(BUILD)/tests/message/panel $(BUILD)/tests/message/observer $(BUILD)/tests/controls/access_run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LOPIX_MESSAGE_ACCESS 1 --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/controls/access_run" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private

# The message with Undo in its own window, plain and under Lopix-Composite.
message-live:
	$(MAKE) -f message.mk message-live

controls-test: controls-check controls-gallery password-gallery password-outside message-gallery controls-unit controls-access message-access message-live
