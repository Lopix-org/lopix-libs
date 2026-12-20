include accessible-values.mk

TABLE_PROGRAMS := tests/table/gallery tests/table/panel tests/table/observer
.PHONY: table table-access table-reader $(addprefix check-,$(TABLE_PROGRAMS))
$(addprefix check-,$(TABLE_PROGRAMS)): check-%: %.fsc
	$(COMPILE) --check $<
$(BUILD)/tests/table/observer: tests/keyed_access/reader.fsc
table: check-tests/table/gallery $(BUILD)/tests/table/gallery $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/table
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --setenv PATH /usr/bin \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/table" /output \
		--ro-bind "$(abspath $(BUILD))/tests/table/gallery" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private

table-access table-reader: check-tests/table/panel check-tests/table/observer $(BUILD)/tests/table/panel $(BUILD)/tests/table/observer $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin $(TABLE_ORCA) --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/table" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private
table-reader: TABLE_ORCA = --ro-bind "$(ORCA_ROOT)" /reader --setenv VALUE_READER 1 \
	--setenv PATH /reader/usr/bin:/usr/bin --setenv LD_LIBRARY_PATH /reader/usr/lib \
	--setenv PYTHONPATH /reader/usr/lib/python3.14/site-packages --setenv LANG C.UTF-8 \
	--setenv GI_TYPELIB_PATH /reader/usr/lib/girepository-1.0 --symlink usr/bin /bin \
	--setenv XDG_DATA_DIRS /reader/usr/share:/usr/share --setenv GSETTINGS_BACKEND memory \
	--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime
