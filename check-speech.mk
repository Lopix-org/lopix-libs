include sheet-demo.mk
.DEFAULT_GOAL := check-speech
.NOTPARALLEL:
SPEECH := $(BUILD)/tests/check_speech
$(eval $(call observed,read_demo,sheet_demo))
$(SPEECH)/observer: COMPILE += -I tests -I $(IMPORTS)
$(SPEECH)/observer: $(addprefix $(IMPORTS)/,read_keys.fsc read_values.fsc read_entry.fsc read_sheet.fsc read_demo.fsc) tests/keyed_access/reader.fsc
.PHONY: check-speech speech-graphite speech-silver
check-speech: speech-graphite speech-silver
speech-silver: SCHEME = --setenv READING_SILVER 1
# No sound plugins: with an empty home Orca would search all of them at each start.
speech-graphite speech-silver: $(PANEL) $(SPEECH)/observer $(SPEECH)/native $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/$@
	timeout -k 3s 120s $(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 $(SCHEME) \
		--ro-bind "$(ORCA_ROOT)" /reader --setenv SHEET_READER 1 --setenv LOPIX_READER_CLIENT 1 --symlink /output/debug /tmp/debug \
		--setenv PATH /reader/usr/bin:/usr/bin --setenv LD_LIBRARY_PATH /reader/usr/lib \
		--setenv PYTHONPATH /reader/usr/lib/python3.14/site-packages \
		--setenv GI_TYPELIB_PATH /reader/usr/lib/girepository-1.0 --symlink usr/bin /bin \
		--setenv XDG_DATA_DIRS /reader/usr/share:/usr/share --setenv GSETTINGS_BACKEND memory \
		--setenv GST_PLUGIN_SYSTEM_PATH_1_0 /none \
		--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/$@" /output \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--tmpfs /suite/tests/access \
		--ro-bind "$(abspath $(PANEL))" /suite/tests/access/panel \
		--ro-bind "$(abspath $(SPEECH))/observer" /suite/tests/access/observer \
		/usr/bin/dbus-run-session -- /suite/tests/private
