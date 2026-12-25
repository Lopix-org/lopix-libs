GALLERY_CLIENT := tests/sheet_reflow/live
include gallery-runner.mk

# Reuse the demo's XTEST driver and independent root observer.
DRIVER := $(BUILD)/reflow-imports/driver.fsc
$(DRIVER): tests/sheet_demo/live.fsc sheet-reflow.mk | $(BUILD)/reflow-imports
	$(file >$@,$(subst fn main(),fn demo_main(),$(file <$<)))
$(BUILD)/reflow-imports:
	mkdir -p $@
$(BUILD)/$(GALLERY_CLIENT): COMPILE += -I tests -I $(BUILD)/reflow-imports
$(BUILD)/$(GALLERY_CLIENT): $(DRIVER) tests/gallery_runner/frame.fsc $(wildcard examples/sheet/*.fsc) tests/sheet_demo/inside.fsc
.PHONY: sheet-reflow
sheet-reflow: gallery-plain-1920x1080
