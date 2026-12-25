# The grid of characters on a private server.
#   make -f grid.mk grid-live        paints, selects, copies and pastes 5 MB, is read
#   make -f grid.mk grid-speed       numbers, under a minute
#   make -f grid.mk grid-pictures    both themes at four scales in build/grid
include Makefile
COMPILE += -I tests

.PHONY: grid-live grid-speed grid-pictures
grid-speed: $(BUILD)/tests/grid/speed
	timeout -k 3s 90s $(ISOLATE) --chdir /tmp/home --perms 1777 --dir /tmp/.X11-unix \
		--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind "$(abspath $(SERVER))" /server /suite/tests/grid/speed
grid-pictures: $(BUILD)/tests/grid/pictures
	mkdir -p build/grid
	$(ISOLATE) --chdir /tmp/home --bind "$(abspath build/grid)" /output /suite/tests/grid/pictures /output
grid-live: $(BUILD)/tests/grid/desktop $(BUILD)/examples/grid $(BUILD)/examples/text
	mkdir -p build/grid
	timeout -k 3s 90s $(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 \
		--perms 1777 --dir /tmp/.X11-unix --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath build/grid)" /output \
		/usr/bin/dbus-run-session -- /suite/tests/grid/desktop
