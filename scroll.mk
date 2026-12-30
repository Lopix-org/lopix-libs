# Fractions of a wheel step from a real X server: Xorg without a graphics card or devices of
# the computer (video driver dummy), and a pointer that this test moves (input driver
# inputtest, part of the server). lopix-server makes only whole steps, see stage.mk.
#   make -f scroll.mk scroll     set XLIBRE to the executable and DUMMY_DRIVERS to the module directory
include Makefile
COMPILE += -I tests
MODULES := /usr/lib/xorg/modules/xlibre-25

$(BUILD)/tests/scroll/drain.so: tests/scroll/drain.fsc
	mkdir -p $(@D)
	$(COMPILE) --shared $< -o $@

.PHONY: scroll
scroll: $(BUILD)/tests/scroll/live $(BUILD)/tests/scroll/drain.so
	$(ISOLATE) --chdir /tmp/home --perms 1777 --dir /tmp/.X11-unix --dir /var/lib/xkb \
		--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime --setenv PATH /usr/bin --setenv DISPLAY :99 \
		--symlink usr/bin /bin --tmpfs /etc/X11 --tmpfs /usr/share/X11/xorg.conf.d \
		--ro-bind "$(abspath tests/scroll/pad.conf)" /etc/X11/xorg.conf \
		--tmpfs $(MODULES)/drivers --ro-bind "$(DUMMY_DRIVERS)/dummy_drv.so" $(MODULES)/drivers/dummy_drv.so \
		--ro-bind "$(XLIBRE)" /Xorg /usr/bin/timeout 40 /suite/tests/scroll/live
