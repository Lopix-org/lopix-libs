FICSH_ROOT ?= $(HOME)/Desktop/FicshScript
FICSHC ?= $(if $(wildcard $(FICSH_ROOT)/build/ficshc),$(FICSH_ROOT)/build/ficshc,ficshc)
SERVER ?= ../lopix-server/build/lopix-server
MEMORY ?= fast
BUILD := build/$(MEMORY)
AUDIT := --mem-warnings-as-errors --mem-strict-static -Wmem-unchecked-alloc
FLAGS ?= -O2 --memory=$(MEMORY)
COMPILE = $(FICSHC) -I src -I examples -I $(FICSH_ROOT) $(FLAGS) $(AUDIT)
SOURCES := $(wildcard src/lopix/*/*.fsc) examples/scene.fsc
PROGRAMS := examples/gallery tests/contracts/values tests/widgets/states tests/contracts/live tests/private
unexport DISPLAY XAUTHORITY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
# Nothing moves in the tests, so that pictures are the same each time.
ISOLATE = bwrap --die-with-parent --unshare-all --clearenv --ro-bind /usr /usr --ro-bind /etc /etc \
	--ro-bind /lib /lib --ro-bind /lib64 /lib64 --dev /dev --proc /proc --tmpfs /tmp \
	--dir /tmp/home --setenv HOME /tmp/home --setenv XDG_CONFIG_HOME /tmp/home \
	--setenv XDG_CACHE_HOME /tmp/home --setenv LOPIX_ISOLATED 1 --setenv LOPIX_APP_MOTION 0 --ro-bind $(abspath $(BUILD)) /suite

.PHONY: all check test gallery smoke strict full clean $(addprefix check-,$(PROGRAMS))
all: $(BUILD)/examples/gallery
check: $(addprefix check-,$(PROGRAMS))
$(addprefix check-,$(PROGRAMS)): check-%: %.fsc
	$(COMPILE) --check $<
$(BUILD)/%: %.fsc $(SOURCES) Makefile VERSION
	mkdir -p $(@D)
	$(COMPILE) $< -o $@.tmp
	mv $@.tmp $@
gallery: all
	$(ISOLATE) --bind $(abspath $(BUILD)) /output --chdir /output /suite/examples/gallery
test: check gallery $(BUILD)/tests/contracts/values $(BUILD)/tests/widgets/states
	$(ISOLATE) --chdir /tmp/home --setenv LOPIX_CONFIG_FIXTURE 1 /suite/tests/contracts/values
	$(ISOLATE) /suite/tests/widgets/states
smoke: $(BUILD)/tests/contracts/live $(BUILD)/tests/private
	$(ISOLATE) --chdir /tmp/home --ro-bind "$(abspath $(SERVER))" /server /suite/tests/private
strict:
	$(MAKE) -B MEMORY=strict FLAGS="-O2 --memory=strict" test smoke
full:
	$(MAKE) -B MEMORY=full FLAGS="-O2 --memory=full --no-proof-elision -g1" test smoke
clean:
	rm -rf build

include keyboard.mk

.PHONY: sync sync-xvfb
sync: $(BUILD)/tests/sync/live $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/sync/live" /suite/tests/contracts/live /suite/tests/private
sync-xvfb: $(BUILD)/tests/sync/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin --dir /var/lib/xkb \
		--setenv LOPIX_XVFB 1 /suite/tests/sync/live

.PHONY: service
SERVICE_PROGRAMS := tests/service/consumer tests/service/mock tests/service/run
service: $(addprefix $(BUILD)/,$(SERVICE_PROGRAMS)) $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/service/run" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private

.PHONY: service-held
service-held: $(BUILD)/tests/service/held
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin /usr/bin/timeout 30 /usr/bin/dbus-run-session -- /suite/tests/service/held

.PHONY: media-remote
media-remote: $(BUILD)/tests/media/remote
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin \
		--dir /tmp/run --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		/usr/bin/timeout 30 /usr/bin/dbus-run-session -- /suite/tests/media/remote

.PHONY: media-audio
media-audio: $(BUILD)/tests/media/speaker $(BUILD)/tests/media/sink
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --symlink usr/bin /bin \
		--setenv LOPIX_TEST_AUDIO 1 --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		/usr/bin/timeout 20 /usr/bin/dbus-run-session -- /suite/tests/media/sink

.PHONY: secret-transfer
secret-transfer: $(BUILD)/tests/service/transfer
	$(ISOLATE) /suite/tests/service/transfer
