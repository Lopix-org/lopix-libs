# Input methods on the isolated software X server, with a pretended IBus on a bus of its
# own. Never the session bus. Pictures go to build/methods.
#   make -f methods.mk methods
include Makefile
COMPILE += -I tests

.PHONY: methods
methods: $(BUILD)/tests/methods/live $(BUILD)/tests/methods/ibus $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p build/methods
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 \
		--setenv LOPIX_READER_CLIENT 1 --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath build/methods)" /output \
		--ro-bind "$(abspath $(BUILD))/tests/methods/live" /suite/tests/contracts/live /suite/tests/private
