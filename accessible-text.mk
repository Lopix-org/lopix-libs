include keyed-access.mk
TEXT_PROGRAMS := tests/accessible_text/panel tests/accessible_text/observer
$(BUILD)/tests/accessible_text/observer: tests/keyed_access/reader.fsc
.PHONY: accessible-text $(addprefix check-,$(TEXT_PROGRAMS))
$(addprefix check-,$(TEXT_PROGRAMS)): check-%: %.fsc
	$(COMPILE) --check $<
accessible-text accessible-text-reader: $(addprefix check-,$(TEXT_PROGRAMS)) $(addprefix $(BUILD)/,$(TEXT_PROGRAMS)) $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin $(ENTRY_ORCA) --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/accessible_text" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private

.PHONY: accessible-text-reader
accessible-text-reader: ENTRY_ORCA = --ro-bind "$(ORCA_ROOT)" /reader --setenv ENTRY_READER 1 \
	--setenv PATH /reader/usr/bin:/usr/bin --setenv LD_LIBRARY_PATH /reader/usr/lib \
	--setenv PYTHONPATH /reader/usr/lib/python3.14/site-packages --setenv LANG C.UTF-8 \
	--setenv GI_TYPELIB_PATH /reader/usr/lib/girepository-1.0 --symlink usr/bin /bin \
	--setenv XDG_DATA_DIRS /reader/usr/share:/usr/share --setenv GSETTINGS_BACKEND memory \
	--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime
