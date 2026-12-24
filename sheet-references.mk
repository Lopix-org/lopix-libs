# Opt in explicitly. Use the existing mapped client, private server and observer.
override GALLERY_CLIENT := tests/sheet_demo/live
include sheet-demo.mk
.DEFAULT_GOAL := sheet-references
ifeq ($(MEMORY),full)
FLAGS += --no-proof-elision -g1
endif

override reference_modes := plain $(if $(strip $(COMPOSITE)),composite) $(if $(strip $(XCOMPMGR)),xcompmgr)
override gallery_output = $(reference_run)/$(gallery_mode)/$(gallery_size)
override checker := $(BUILD)/tests/references/check

.PHONY: sheet-references reference-directory
reference-directory: $(checker)
	$(eval override reference_run := $(shell mktemp -d $(BUILD)/sheet-references.XXXXXXXX))
	$(if $(reference_run),$(info Native captures in $(reference_run)),$(error cannot allocate capture directory))

$(gallery_cases): | reference-directory

# Each comparison sees just one mode and the same read-only approved tree.
override comparisons := $(addprefix compare-,$(reference_modes))
.PHONY: $(comparisons)
sheet-references: $(comparisons)
$(comparisons): compare-%: gallery-%-800x600 gallery-%-1024x768 gallery-%-1920x1080
	$(ISOLATE) --ro-bind "$(abspath tests/references)" /approved \
		--ro-bind "$(abspath $(reference_run)/$*)" /actual --chdir /tmp/home /suite/tests/references/check $*
