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
# No ambient bus, service activation, persistent home, or real keyring.
KEYRING_FIXTURE ?= ../lopix-keyring/build/crypto4-$(MEMORY)/provider
SECRET_CLIENT := $(BUILD)/tests/service/secrets
SECRET_SANDBOX = timeout 30 bwrap --die-with-parent --new-session --unshare-all --clearenv \
	--ro-bind /usr /usr --ro-bind /etc /etc --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib64 /lib64 \
	--tmpfs /usr/share/dbus-1/services --tmpfs /etc/pam.d --dev /dev --proc /proc --tmpfs /tmp \
	--perms 0700 --dir /tmp/home --perms 0700 --dir /tmp/run --setenv XDG_RUNTIME_DIR /tmp/run \
	--setenv HOME /tmp/home --setenv LANG C.UTF-8 --setenv PATH /usr/bin --setenv LOPIX_KEYRING_TEST 1 \
	--ro-bind $(abspath $(SECRET_CLIENT)) /suite/native --chdir /tmp
.PHONY: secrets secrets-keyring secrets-gnome
secrets: $(SECRET_CLIENT) $(BUILD)/tests/service/secret_events
	$(SECRET_SANDBOX) dbus-run-session -- /suite/native absent
	$(SECRET_SANDBOX) --ro-bind "$(abspath $(BUILD)/tests/service/secret_events)" /suite/events dbus-run-session -- /suite/events
secrets-keyring: $(SECRET_CLIENT)
	$(SECRET_SANDBOX) --ro-bind "$(abspath $(KEYRING_FIXTURE))" /suite/provider dbus-run-session -- /suite/native fixture
secrets-gnome: $(SECRET_CLIENT)
	$(SECRET_SANDBOX) --setenv LOPIX_OTHER_PROVIDER 1 dbus-run-session -- sh -ec \
	'head -c 24 /dev/urandom | base64 | gnome-keyring-daemon --daemonize --unlock --components=secrets >/dev/null; \
	gnome-keyring-daemon --start --components=secrets >/dev/null; \
	/suite/native store; /suite/native verify; /suite/native remove; /suite/native missing'
