.PHONY: keyboard keyboard-xvfb
keyboard: $(BUILD)/tests/keyboard/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --ro-bind "$(abspath $(SERVER))" /server --ro-bind "$(abspath $(BUILD))/tests/keyboard/live" /suite/tests/contracts/live /suite/tests/private
keyboard-xvfb: $(BUILD)/tests/keyboard/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --dir /var/lib/xkb --setenv LOPIX_XVFB 1 /suite/tests/keyboard/live
