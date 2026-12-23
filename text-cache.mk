include Makefile

.PHONY: text-cache-check text-cache-test
text-cache-check:
	$(COMPILE) --check tests/text_cache/run.fsc

$(BUILD)/tests/text_cache/run: tests/text_cache/run.fsc $(SOURCES) text-cache.mk Makefile VERSION
	mkdir -p $(@D)
	$(COMPILE) $< -o $@.tmp
	mv $@.tmp $@

text-cache-test: text-cache-check $(BUILD)/tests/text_cache/run
	$(ISOLATE) /suite/tests/text_cache/run
