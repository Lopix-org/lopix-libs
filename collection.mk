include Makefile

.PHONY: collection
collection: $(BUILD)/tests/collection/gallery $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/collection
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --setenv PATH /usr/bin \
		--ro-bind "$(abspath $(SERVER))" /server --bind "$(abspath $(BUILD))/collection" /output \
		--ro-bind "$(abspath $(BUILD))/tests/collection/gallery" /suite/tests/contracts/live \
		/usr/bin/dbus-run-session -- /suite/tests/private
