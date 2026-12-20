include Makefile

.PHONY: ui-layout
ui-layout: $(BUILD)/tests/ui_layout/gallery $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	mkdir -p $(BUILD)/ui-layout
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --ro-bind "$(abspath $(SERVER))" /server \
		--bind "$(abspath $(BUILD))/ui-layout" /output \
		--ro-bind "$(abspath $(BUILD))/tests/ui_layout/gallery" /suite/tests/contracts/live /suite/tests/private
