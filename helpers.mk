include Makefile

.PHONY: helpers-check helpers-test
helpers-check:
	$(COMPILE) --check src/lopix/config/file.fsc
	$(COMPILE) --check src/lopix/config/schema.fsc
	$(COMPILE) --check src/lopix/service/cache.fsc
	$(COMPILE) --check src/lopix/draw/argb.fsc
	$(COMPILE) --check tests/helpers/run.fsc

$(BUILD)/tests/helpers/run: tests/helpers/run.fsc $(SOURCES) helpers.mk Makefile VERSION
	mkdir -p $(@D)
	$(COMPILE) $< -o $@.tmp
	mv $@.tmp $@

helpers-test: helpers-check $(BUILD)/tests/helpers/run
	$(ISOLATE) --chdir /tmp/home /suite/tests/helpers/run
