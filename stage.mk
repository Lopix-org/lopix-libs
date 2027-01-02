# A surface with ready-made pictures on the isolated software X server, and
# examples/moving.fsc. Then a small window under our window manager and without one.
# Pictures go to build/stage. No graphics card.
#   make -f stage.mk stage WM=/path/to/lopix-wm
# One part of the second test: stage-small, stage-hold or stage-pictures. With -j2 two at once.
include Makefile
COMPILE += -I tests
WM ?= ../lopix-desktop/build/lopix-wm
# Draws round corners and shadows in the pictures. Without it they are missing there.
COMPOSITOR ?= ../lopix-composite/build/lopix-composite
ifneq ($(wildcard $(COMPOSITOR)),)
stage-small stage-hold stage-pictures: EXTRA += --ro-bind "$(abspath $(COMPOSITOR))" /compositor
endif

.PHONY: stage stage-hands stage-small stage-hold stage-pictures
stage: stage-hands $(BUILD)/tests/stage/live $(BUILD)/examples/moving $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p build/stage
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 \
		--setenv LOPIX_READER_CLIENT 1 --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath build/stage)" /output \
		--ro-bind "$(abspath $(BUILD))/tests/stage/live" /suite/tests/contracts/live /suite/tests/private
stage-hands: stage-small stage-hold stage-pictures
stage-small stage-hold stage-pictures: $(BUILD)/tests/stage/hands $(BUILD)/examples/player
	mkdir -p build/stage
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 \
		--perms 1777 --dir /tmp/.X11-unix --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind "$(abspath $(SERVER))" /server --ro-bind "$(abspath $(WM))" /wm --bind "$(abspath build/stage)" /output \
		$(EXTRA) /suite/tests/stage/hands $(@:stage-%=%)
