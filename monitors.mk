# Menus and panels of the application kit on two displays of the isolated X server.
#   make -f monitors.mk monitors
include Makefile
COMPILE += -I tests

.PHONY: monitors
monitors: $(BUILD)/tests/monitors/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 --setenv LOPIX_TWO_DISPLAYS 1 \
		--setenv LOPIX_READER_CLIENT 1 --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/monitors/live" /suite/tests/contracts/live /suite/tests/private
