include outputs.mk

.PHONY: dual
dual: $(BUILD)/tests/outputs/live
	bwrap --unshare-all --new-session --clearenv --die-with-parent \
		--ro-bind /usr /usr --ro-bind /etc /etc --dev /dev --proc /proc \
		--symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib64 /lib64 \
		--tmpfs /tmp --perms 1777 --dir /tmp/.X11-unix --dir /tmp/home \
		--perms 0700 --dir /tmp/run --dir /var/lib/xkb --chdir /tmp \
		--setenv XDG_RUNTIME_DIR /tmp/run --setenv LANG C.UTF-8 \
		--setenv HOME /tmp/home --setenv PATH /usr/bin:/bin \
		--setenv LOPIX_ISOLATED 1 --setenv LOPIX_PRIVATE_FIXTURE 1 --setenv LOPIX_DUMMY_PAIR 1 \
		--tmpfs /etc/X11 --tmpfs /usr/share/X11/xorg.conf.d --dir /etc/X11/xorg.conf.d \
		--ro-bind "$(DUMMY_CONFIG)" /etc/X11/xorg.conf \
		--tmpfs /usr/lib/xorg/modules/xlibre-25/drivers \
		--ro-bind "$(DUMMY_DRIVER)" /usr/lib/xorg/modules/xlibre-25/drivers/dummy_drv.so \
		--ro-bind "$(XINIT)" /xinit --ro-bind "$(abspath $<)" /probe \
		-- /usr/bin/timeout 20 /usr/bin/dbus-run-session -- /xinit /probe -- /usr/lib/Xorg :99 \
		-nolisten tcp -novtswitch -sharevts -logfile /tmp/x.log >$(BUILD)/dual.log 2>&1
	grep -Fx 'Tests passed: 5, failed: 0' $(BUILD)/dual.log
