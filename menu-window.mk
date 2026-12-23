# Mapped menu windows, plain and under Lopix-Composite.
override GALLERY_CLIENT := tests/menu_window/live
include gallery-runner.mk

.PHONY: menu-window
.DEFAULT_GOAL := menu-window
menu-window: gallery-plain-1024x768 gallery-composite-1024x768
