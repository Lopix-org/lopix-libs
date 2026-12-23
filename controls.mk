include Makefile
COMPILE += -I tests
unexport AT_SPI_BUS_ADDRESS

CONTROLS_PROGRAMS := examples/controls_gallery tests/controls/unit tests/controls/access_panel tests/controls/access_observer tests/controls/access_run
.PHONY: controls-check controls-gallery controls-unit controls-access controls-test $(addprefix check-,$(CONTROLS_PROGRAMS))

$(addprefix check-,$(CONTROLS_PROGRAMS)): check-%: %.fsc
	$(COMPILE) --check $<

controls-check: $(addprefix check-,$(CONTROLS_PROGRAMS))

controls-gallery: $(BUILD)/examples/controls_gallery
	mkdir -p $(BUILD)/controls
	$(ISOLATE) --bind $(abspath $(BUILD))/controls /output --chdir /output /suite/examples/controls_gallery

controls-unit: $(BUILD)/tests/controls/unit
	$(ISOLATE) /suite/tests/controls/unit

controls-access: $(BUILD)/tests/controls/access_panel $(BUILD)/tests/controls/access_observer $(BUILD)/tests/controls/access_run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/controls/access_run" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private

controls-test: controls-check controls-gallery controls-unit controls-access
