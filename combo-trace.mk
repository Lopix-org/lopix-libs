override GALLERY_CLIENT := tests/combo/live
include gallery-runner.mk

# Same client and supervisor, separate captures for the unsynchronized trace.
$(gallery_cases): ISOLATE += --setenv LOPIX_COMBO_RAPID 1
gallery_output = $(BUILD)/combo-rapid/$(gallery_mode)/$(gallery_size)
