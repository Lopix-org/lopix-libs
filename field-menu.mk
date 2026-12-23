# The text field's edit menu, plain and under Lopix-Composite.
override GALLERY_CLIENT := tests/field_menu/live
include gallery-runner.mk
$(BUILD)/tests/field_menu/live: COMPILE += -I tests

.PHONY: field-menu
.DEFAULT_GOAL := field-menu
field-menu: gallery-plain-1024x768 gallery-composite-1024x768
