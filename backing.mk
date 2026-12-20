GALLERY_CLIENT ?= tests/backing/live
include gallery-runner.mk

$(BUILD)/tests/backing/live: COMPILE += -I tests
$(BUILD)/tests/backing/live: tests/gallery_runner/frame.fsc backing.mk

.PHONY: backing
backing: gallery-plain-1024x768 gallery-composite-1024x768 gallery-xcompmgr-1024x768
