include Makefile
unexport AT_SPI_BUS_ADDRESS
.DEFAULT_GOAL := registration
.PHONY: registration registration-held registration-index registration-cold
registration: registration-held registration-cold
registration-index: EXTRA = --setenv INDEX_ONLY 1
registration-held registration-index: $(BUILD)/tests/access_registration/run
	$(COMPILE) --check tests/access_registration/run.fsc
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin $(EXTRA) /usr/bin/timeout 18 dbus-run-session -- /suite/tests/access_registration/run
registration-cold: $(BUILD)/tests/access_registration/run
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv COLD_REGISTRY 1 \
		--ro-bind /usr/share/dbus-1/accessibility-services /usr/share/dbus-1/services \
		/usr/bin/timeout 12 dbus-run-session -- /suite/tests/access_registration/run
