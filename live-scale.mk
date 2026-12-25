include sheet-demo.mk

# The same example with sixty pages instead of twelve, in the build tree only.
wide := $(IMPORTS)/wide.fsc
inside := $(IMPORTS)/wide_inside.fsc
driver := $(IMPORTS)/driver.fsc
$(wide): examples/sheet/app.fsc live-scale.mk | $(IMPORTS)
	$(file >$@,$(subst const PAGES = 12,const PAGES = 60,$(file <$<)))
$(inside): tests/sheet_demo/inside.fsc live-scale.mk | $(IMPORTS)
	$(file >$@,$(subst sheet.app as example,wide as example,$(file <$<)))
$(driver): tests/sheet_demo/live.fsc live-scale.mk | $(IMPORTS)
	$(file >$@,$(subst sheet_demo.inside as app,wide_inside as app,$(subst fn main(),fn original_main(),$(file <$<))))

scale := $(BUILD)/tests/live_scale
$(scale)/panel $(scale)/observer: COMPILE += -I tests -I $(IMPORTS)
$(scale)/panel $(scale)/observer: tests/live_scale/sync.fsc live-scale.mk
$(scale)/panel: $(wide) $(inside) $(driver) $(wildcard examples/sheet/*.fsc) tests/gallery_runner/frame.fsc
$(eval $(call observed,read_bounds,popup_bounds))
$(scale)/observer: $(IMPORTS)/read_bounds.fsc
$(scale)/observer: $(addprefix $(IMPORTS)/,read_keys.fsc read_values.fsc read_entry.fsc read_sheet.fsc) tests/keyed_access/reader.fsc

scale_modes := live-plain live-composite live-xcompmgr
.PHONY: live-scale $(scale_modes)
live-scale: $(scale_modes)
scale_mode = $(patsubst live-%,%,$@)
scale_output = $(BUILD)/live-scale/$(scale_mode)
scale_manager = $(if $(filter composite,$(scale_mode)),$(COMPOSITE),$(XCOMPMGR))
$(scale_modes): $(scale)/panel $(scale)/observer $(BUILD)/tests/private $(BUILD)/tests/gallery_runner/run $(BUILD)/tests/access/run
	mkdir -p $(scale_output)
	timeout -k 3s 60s $(ISOLATE) --new-session --chdir /tmp/home \
		--setenv PATH /usr/bin --setenv LANG C.UTF-8 --perms 0700 --dir /tmp/runtime \
		--setenv XDG_RUNTIME_DIR /tmp/runtime --setenv LOPIX_GALLERY_MODE $(scale_mode) \
		--setenv LOPIX_GALLERY_SIZE 1366x768 --ro-bind "$(abspath $(SERVER))" /server \
		$(if $(filter-out plain,$(scale_mode)),--ro-bind "$(abspath $(or $(scale_manager),$(error missing manager for $@)))" /manager) \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /client --ro-bind "$(abspath $(scale))" /suite/tests/access \
		--bind "$(abspath $(scale_output))" /output /usr/bin/dbus-run-session -- /suite/tests/private
