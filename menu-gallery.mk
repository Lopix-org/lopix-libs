# The concept menus and their states: both themes, high contrast, three scales,
# with and without a compositor.
include Makefile

$(BUILD)/tests/menu_gallery/gallery: COMPILE += -I tests
$(BUILD)/tests/menu_gallery/gallery: tests/menu_gallery/page.fsc tests/gallery_runner/app.fsc

.PHONY: menu-gallery
menu-gallery: $(BUILD)/tests/menu_gallery/gallery
	mkdir -p $(BUILD)/menu-gallery
	$(ISOLATE) --bind "$(abspath $(BUILD))/menu-gallery" /output --chdir /output /suite/tests/menu_gallery/gallery
