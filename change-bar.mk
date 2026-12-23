# Settings bottom bar and dialogs: the concept's pictures, states, input and speech.
include keyed-access.mk

CHANGE_PROGRAMS := examples/change_gallery tests/change_bar/unit tests/change_bar/panel
$(addprefix $(BUILD)/,$(CHANGE_PROGRAMS)): examples/setting_pages.fsc examples/change_pages.fsc
$(BUILD)/tests/change_bar/observer: tests/keyed_access/reader.fsc
.PHONY: change-bar change-bar-gallery change-bar-unit change-bar-access change-bar-speech
change-bar-gallery: $(BUILD)/examples/change_gallery
	mkdir -p $(BUILD)/change-bar
	$(ISOLATE) --setenv LANG C.UTF-8 --bind "$(abspath $(BUILD))/change-bar" /output --chdir /output /suite/examples/change_gallery

change-bar-unit: $(BUILD)/tests/change_bar/unit
	$(ISOLATE) --setenv LANG C.UTF-8 /suite/tests/change_bar/unit

change-bar-access change-bar-speech: $(addprefix $(BUILD)/tests/,change_bar/panel change_bar/observer access/run private contracts/live)
	mkdir -p $(BUILD)/change-bar
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --setenv LANG C.UTF-8 $(BAR_ORCA) --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(BUILD))/tests/change_bar" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private

change-bar: change-bar-gallery change-bar-unit change-bar-access

# The same with a real Orca from ORCA_ROOT. It is not part of change-bar. No sound
# plugins: with an empty home Orca would search all of them at each start.
change-bar-speech: BAR_ORCA = --ro-bind "$(ORCA_ROOT)" /reader --setenv BAR_READER 1 --bind "$(abspath $(BUILD))/change-bar" /output \
	--setenv PATH /reader/usr/bin:/usr/bin --setenv LD_LIBRARY_PATH /reader/usr/lib \
	--setenv PYTHONPATH /reader/usr/lib/python3.14/site-packages \
	--setenv GI_TYPELIB_PATH /reader/usr/lib/girepository-1.0 --symlink usr/bin /bin \
	--setenv XDG_DATA_DIRS /reader/usr/share:/usr/share --setenv GSETTINGS_BACKEND memory \
	--setenv GST_PLUGIN_SYSTEM_PATH_1_0 /none \
	--perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime
