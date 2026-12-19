include Makefile
unexport AT_SPI_BUS_ADDRESS
ACCESS_PROGRAMS := tests/access/panel tests/access/observer tests/access/run
.PHONY: access $(addprefix check-,$(ACCESS_PROGRAMS))
$(addprefix check-,$(ACCESS_PROGRAMS)): check-%: %.fsc
	$(COMPILE) --check $<
.PHONY: access-flat access-frame
access: access-flat access-frame
access-frame: SHAPE = --setenv LOPIX_TEST_FRAME 1
access-flat access-frame: $(addprefix check-,$(ACCESS_PROGRAMS)) $(addprefix $(BUILD)/,$(ACCESS_PROGRAMS)) $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) $(SHAPE) --chdir /tmp/home --setenv PATH /usr/bin --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private
