# Every test that calls the code directly, in one run: make -f quick.mk quick
# One line in tests/quick.tsv is one test. No display.
include Makefile
COMPILE += -I tests

QUICK_TESTS := $(shell sed '/^[^a-z]/d' tests/quick.tsv)
# ONLY=app/run runs that one.
ONLY ?= $(QUICK_TESTS)
QUICK_CHOSEN := $(filter $(ONLY),$(QUICK_TESTS))
ifeq ($(QUICK_CHOSEN),)
$(error ONLY=$(ONLY) names no line of tests/quick.tsv)
endif

# The quick test of examples/starter, with the library of this checkout.
$(BUILD)/tests/starter/run: COMPILE += -I examples/starter/src -I examples/starter/tests
$(BUILD)/tests/starter/run: $(wildcard examples/starter/src/*.fsc examples/starter/tests/*.fsc)

.PHONY: quick $(QUICK_TESTS:%=quick-run/%)
quick: $(QUICK_CHOSEN:%=quick-run/%)
	@echo "quick: $(words $(QUICK_CHOSEN)) tests passed"
$(QUICK_TESTS:%=quick-run/%): quick-run/%: $(BUILD)/tests/%
	@$(ISOLATE) --chdir /tmp/home --dir /tmp/run --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--setenv DISPLAY :99 --ro-bind $(abspath src) /source \
		--ro-bind $(abspath docs) /guide --ro-bind $(abspath tests/pictures/files) /pictures --ro-bind $(abspath tests/app/guide.fsc) /guide.fsc /usr/bin/timeout 30 /suite/tests/$*
	@echo "PASS $*"
