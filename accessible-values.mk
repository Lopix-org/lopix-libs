include keyed-access.mk
VALUE_PROGRAMS := tests/accessible_values/panel tests/accessible_values/observer
$(BUILD)/tests/accessible_values/observer: tests/keyed_access/reader.fsc
.PHONY: accessible-values $(addprefix check-,$(VALUE_PROGRAMS))
$(addprefix check-,$(VALUE_PROGRAMS)): check-%: %.fsc
	$(COMPILE) --check $<
accessible-values accessible-values-reader: $(addprefix check-,$(VALUE_PROGRAMS)) $(addprefix $(BUILD)/,$(VALUE_PROGRAMS)) $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin $(VALUE_ORCA) --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/accessible_values" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private

.PHONY: accessible-values-reader
accessible-values-reader: VALUE_ORCA = --ro-bind "$(ORCA_ROOT)" /reader --setenv VALUE_READER 1 \
	--setenv PATH /reader/usr/bin:/usr/bin --setenv LD_LIBRARY_PATH /reader/usr/lib \
	--setenv PYTHONPATH /reader/usr/lib/python3.14/site-packages --setenv LANG C.UTF-8 \
	--setenv GI_TYPELIB_PATH /reader/usr/lib/girepository-1.0 --symlink usr/bin /bin \
	--setenv XDG_DATA_DIRS /reader/usr/share:/usr/share --setenv GSETTINGS_BACKEND memory \
	--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime
