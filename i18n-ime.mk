include Makefile

.PHONY: i18n-ime-check i18n-ime-test
i18n-ime-check:
	$(COMPILE) --check src/lopix/i18n/catalog.fsc
	$(COMPILE) --check src/lopix/i18n/locale.fsc
	$(COMPILE) --check src/lopix/platform/ime_client.fsc
	$(COMPILE) --check tests/i18n_ime/mock_ibus.fsc
	$(COMPILE) --check tests/i18n_ime/run.fsc

$(BUILD)/tests/i18n_ime/mock_ibus: tests/i18n_ime/mock_ibus.fsc $(SOURCES) i18n-ime.mk Makefile VERSION
	mkdir -p $(@D)
	$(COMPILE) $< -o $@.tmp
	mv $@.tmp $@

$(BUILD)/tests/i18n_ime/run: tests/i18n_ime/run.fsc $(SOURCES) i18n-ime.mk Makefile VERSION
	mkdir -p $(@D)
	$(COMPILE) $< -o $@.tmp
	mv $@.tmp $@

i18n-ime-test: i18n-ime-check $(BUILD)/tests/i18n_ime/mock_ibus $(BUILD)/tests/i18n_ime/run
	$(ISOLATE) --setenv PATH /usr/bin /usr/bin/dbus-run-session -- timeout 30 /suite/tests/i18n_ime/run
