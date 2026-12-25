include Makefile
unexport AT_SPI_BUS_ADDRESS
COMPILE += -I tests -I $(BUILD)/imports
SHEET_ACCESS := tests/sheet_access/panel tests/sheet_access/observer
.PHONY: sheet-access sheet-reader $(addprefix check-,$(SHEET_ACCESS))
$(addprefix check-,$(SHEET_ACCESS)): check-%: %.fsc
	$(COMPILE) --check $<
sheet-reader: READER = --ro-bind "$(ORCA_ROOT)" /reader --setenv SHEET_READER 1 --symlink /output/debug /tmp/debug \
	--setenv PATH /reader/usr/bin:/usr/bin --setenv LD_LIBRARY_PATH /reader/usr/lib \
	--setenv PYTHONPATH /reader/usr/lib/python3.14/site-packages \
	--setenv GI_TYPELIB_PATH /reader/usr/lib/girepository-1.0 --symlink usr/bin /bin \
	--setenv XDG_DATA_DIRS /reader/usr/share:/usr/share --setenv GSETTINGS_BACKEND memory \
	--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime
sheet-access sheet-reader: $(addprefix check-,$(SHEET_ACCESS)) $(addprefix $(BUILD)/,$(SHEET_ACCESS)) $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/$@
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 $(READER) \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/$@" /output \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/sheet_access" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private

# ficshc chooses an imported main before the local entry point. Expose the
# existing test helpers under private module names in the export only.
HELPERS := $(BUILD)/imports
$(HELPERS):
	mkdir -p $@
define fixture
$(HELPERS)/$(1).fsc: tests/$(2).fsc sheet-access.mk | $(HELPERS)
	$$(file >$$@,$$(subst fn main(),fn fixture_main(),$$(file <$$<)))
endef
$(eval $(call fixture,mapped_sheet,sheet/live))
$(eval $(call fixture,read_keys,keyed_access/observer))
$(eval $(call fixture,read_values,accessible_values/observer))
$(eval $(call fixture,read_entry,editor/observer))
check-tests/sheet_access/panel $(BUILD)/tests/sheet_access/panel: $(wildcard examples/sheet/*.fsc tests/sheet/*.fsc tests/sheet_access/publish.fsc) $(HELPERS)/mapped_sheet.fsc
check-tests/sheet_access/observer $(BUILD)/tests/sheet_access/observer: tests/keyed_access/reader.fsc $(addprefix $(HELPERS)/,read_keys.fsc read_values.fsc read_entry.fsc)

.PHONY: sheet-offline
sheet-offline: $(BUILD)/tests/sheet_access/panel $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/$@
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --setenv PATH /usr/bin --setenv NO_ACCESS 1 \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/$@" /output \
		--ro-bind "$(abspath $(BUILD))/tests/sheet_access/panel" /suite/tests/contracts/live /suite/tests/private
