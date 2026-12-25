GALLERY_CLIENT := tests/sheet_demo/live
include gallery-runner.mk
DEMO := $(BUILD)/examples/property_sheet
LIVE := $(BUILD)/tests/sheet_demo/live
$(DEMO) $(LIVE): $(wildcard examples/sheet/*.fsc) tests/sheet_demo/inside.fsc sheet-demo.mk
$(LIVE): COMPILE += -I tests
$(LIVE): tests/gallery_runner/frame.fsc
.PHONY: sheet-demo demo-check
sheet-demo: $(DEMO)
demo-check:
	$(COMPILE) --check examples/property_sheet.fsc

# Share the access fixture's private reader imports without changing its targets.
IMPORTS := $(BUILD)/demo-imports
$(IMPORTS):
	mkdir -p $@
define observed
$(IMPORTS)/$(1).fsc: tests/$(2)/observer.fsc sheet-demo.mk | $(IMPORTS)
	$$(file >$$@,$$(subst fn main(),fn original_main(),$$(file <$$<)))
endef
$(eval $(call observed,read_keys,keyed_access))
$(eval $(call observed,read_values,accessible_values))
$(eval $(call observed,read_entry,editor))
$(eval $(call observed,read_sheet,sheet_access))
PANEL := $(BUILD)/tests/sheet_demo/panel
OBSERVER := $(BUILD)/tests/sheet_demo/observer
$(PANEL): COMPILE += -I tests
$(PANEL): $(wildcard examples/sheet/*.fsc) tests/sheet_demo/inside.fsc
$(OBSERVER): COMPILE += -I tests -I $(IMPORTS)
$(OBSERVER): $(addprefix $(IMPORTS)/,read_keys.fsc read_values.fsc read_entry.fsc read_sheet.fsc) tests/keyed_access/reader.fsc
.PHONY: demo-access demo-reader
demo-reader: READER = --ro-bind "$(ORCA_ROOT)" /reader --setenv SHEET_READER 1 --symlink /output/debug /tmp/debug \
	--setenv PATH /reader/usr/bin:/usr/bin --setenv LD_LIBRARY_PATH /reader/usr/lib \
	--setenv PYTHONPATH /reader/usr/lib/python3.14/site-packages \
	--setenv GI_TYPELIB_PATH /reader/usr/lib/girepository-1.0 --symlink usr/bin /bin \
	--setenv XDG_DATA_DIRS /reader/usr/share:/usr/share --setenv GSETTINGS_BACKEND memory \
	--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime
demo-access demo-reader: $(PANEL) $(OBSERVER) $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/$@
	timeout -k 3s 60s $(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 $(READER) \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/$@" /output \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/sheet_demo" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private

.PHONY: demo-launch
demo-launch: $(DEMO) $(BUILD)/tests/sheet_demo/launch $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	timeout -k 3s 30s $(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 \
		--ro-bind "$(abspath $(SERVER))" /server --ro-bind "$(abspath $(BUILD))/tests/sheet_demo/launch" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private
