include Makefile

.PHONY: routing
routing: $(BUILD)/tests/routing/surface
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 /suite/tests/routing/surface
