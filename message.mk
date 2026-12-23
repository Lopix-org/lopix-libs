# The message window, plain and under Lopix-Composite.
override GALLERY_CLIENT := tests/message/live
include gallery-runner.mk

$(BUILD)/tests/message/live: COMPILE += -I tests
$(BUILD)/tests/message/live: tests/gallery_runner/frame.fsc

.PHONY: message-live
.DEFAULT_GOAL := message-live
message-live: gallery-plain-1024x768 gallery-composite-1024x768
