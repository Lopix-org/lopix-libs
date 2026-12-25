# A surface with ready-made pictures on the isolated software X server, and
# examples/moving.fsc. Pictures of it go to build/stage. No graphics card.
#   make -f stage.mk stage
include Makefile
COMPILE += -I tests

.PHONY: stage
stage: $(BUILD)/tests/stage/live $(BUILD)/examples/moving $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p build/stage
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --setenv LANG C.UTF-8 \
		--setenv LOPIX_READER_CLIENT 1 --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath build/stage)" /output \
		--ro-bind "$(abspath $(BUILD))/tests/stage/live" /suite/tests/contracts/live /suite/tests/private
