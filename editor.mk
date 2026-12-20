include Makefile
unexport AT_SPI_BUS_ADDRESS
COMPILE += -I tests
.NOTPARALLEL:

.PHONY: editor editor-reader
editor-reader: ENTRY_ORCA = --ro-bind "$(ORCA_ROOT)" /reader --setenv ENTRY_READER 1 \
	--setenv PATH /reader/usr/bin:/usr/bin --setenv LD_LIBRARY_PATH /reader/usr/lib \
	--setenv PYTHONPATH /reader/usr/lib/python3.14/site-packages \
	--setenv GI_TYPELIB_PATH /reader/usr/lib/girepository-1.0 --symlink usr/bin /bin \
	--setenv XDG_DATA_DIRS /reader/usr/share:/usr/share --setenv GSETTINGS_BACKEND memory \
	--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime
$(BUILD)/tests/editor/observer: tests/keyed_access/reader.fsc
editor editor-reader: $(BUILD)/tests/editor/panel $(BUILD)/tests/editor/observer $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/editor
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --setenv PATH /usr/bin $(ENTRY_ORCA) \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/editor" /output \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/editor" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private

.PHONY: editor-offline editor-owner
editor-owner: ISOLATE += --setenv EDITOR_OWNER 1
editor-offline editor-owner: $(BUILD)/tests/editor/panel $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/editor
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --setenv PATH /usr/bin --setenv NO_ACCESS 1 \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/editor" /output \
		--ro-bind "$(abspath $(BUILD))/tests/editor/panel" /suite/tests/contracts/live /suite/tests/private
