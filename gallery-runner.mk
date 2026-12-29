include Makefile

frame_clients := $(addprefix $(BUILD)/tests/,app/resize combo/live menu/live menu_window/live dialog/live popup_owner/live)
$(frame_clients): COMPILE += -I tests
$(frame_clients): tests/gallery_runner/frame.fsc
$(BUILD)/tests/menu_window/live: tests/menu_gallery/page.fsc

# Only an existing library test module, never a command line or host path.
GALLERY_CLIENT ?= tests/choice/gallery
gallery_clients := $(filter-out tests/gallery_runner/run tests/gallery_runner/frame,$(basename $(wildcard tests/*/*.fsc)))
ifneq ($(words $(value GALLERY_CLIENT)),1)
$(error expected one GALLERY_CLIENT)
endif
ifneq ($(filter $(gallery_clients),$(value GALLERY_CLIENT)),$(value GALLERY_CLIENT))
$(error unknown GALLERY_CLIENT)
endif

gallery_sizes := 800x600 1024x768 1366x768 1920x1080
gallery_modes := plain composite xcompmgr
gallery_cases := $(foreach m,$(gallery_modes),$(addprefix gallery-$(m)-,$(gallery_sizes)))
.PHONY: gallery-matrix $(gallery_cases)
gallery-matrix: $(gallery_cases)

gallery_mode = $(word 2,$(subst -, ,$@))
gallery_size = $(word 3,$(subst -, ,$@))
gallery_output = $(BUILD)/gallery-runner/$(GALLERY_CLIENT)/$(gallery_mode)/$(gallery_size)
gallery_manager = $(if $(filter composite,$(gallery_mode)),$(COMPOSITE),$(XCOMPMGR))
gallery_mount = $(if $(filter-out plain,$(gallery_mode)),--ro-bind "$(abspath $(or $(gallery_manager),$(error missing compositor path for $@)))" /manager)

$(gallery_cases): $(BUILD)/tests/private $(BUILD)/tests/gallery_runner/run $(BUILD)/$(GALLERY_CLIENT)
	mkdir -p $(gallery_output)
	timeout -k 3s 60s $(ISOLATE) --new-session --chdir /tmp/home \
		--setenv PATH /usr/bin --setenv LANG C.UTF-8 --perms 0700 --dir /tmp/runtime \
		--setenv XDG_RUNTIME_DIR /tmp/runtime --setenv LOPIX_GALLERY_MODE $(gallery_mode) \
		--setenv LOPIX_GALLERY_SIZE $(gallery_size) --ro-bind "$(abspath $(SERVER))" /server \
		$(gallery_mount) --ro-bind "$(abspath $(BUILD)/$(GALLERY_CLIENT))" /client \
		--bind "$(abspath $(gallery_output))" /output /usr/bin/dbus-run-session -- /suite/tests/private
