FICSH_ROOT ?= $(HOME)/Desktop/FicshScript
FICSHC ?= $(if $(wildcard $(FICSH_ROOT)/build/ficshc),$(FICSH_ROOT)/build/ficshc,ficshc)
SERVER ?= ../lopix-server/build/lopix-server
MEMORY ?= fast
BUILD := build/$(MEMORY)
AUDIT := --mem-warnings-as-errors --mem-strict-static -Wmem-unchecked-alloc
FLAGS ?= -O2 --memory=$(MEMORY)
COMPILE = $(FICSHC) -I src -I examples -I $(FICSH_ROOT) $(FLAGS) $(AUDIT)
SOURCES := $(wildcard src/lopix/*/*.fsc) examples/scene.fsc
PROGRAMS := examples/gallery tests/contracts/values tests/widgets/states tests/contracts/live
unexport DISPLAY
unexport XAUTHORITY

.PHONY: all check test gallery smoke strict clean
all: $(BUILD)/examples/gallery
check:
	@set -e; for src in $(PROGRAMS); do echo "Checking $$src"; $(COMPILE) --check $$src.fsc; done
$(BUILD)/%: %.fsc $(SOURCES) Makefile VERSION
	@mkdir -p $(@D)
	$(COMPILE) $< -o $@.tmp.$$$$ && mv $@.tmp.$$$$ $@
gallery: all
	cd $(BUILD) && ./examples/gallery
test: check gallery $(BUILD)/tests/contracts/values $(BUILD)/tests/widgets/states
	@set -eu; dir=$$(mktemp -d "$(BUILD)/config.XXXXXXXX"); trap 'rm -rf "$$dir"' EXIT; \
	(cd "$$dir" && LOPIX_CONFIG_FIXTURE=1 ../tests/contracts/values); test "$$(stat -c %a "$$dir/config")" = 600; \
	test "$$(ls -A "$$dir")" = config
	$(BUILD)/tests/widgets/states
smoke: $(BUILD)/tests/contracts/live
	sh tests/private.sh "$(SERVER)" "$<"
strict:
	$(MAKE) -B MEMORY=strict FLAGS="-O2 --memory=strict" test smoke
clean:
	rm -rf build
