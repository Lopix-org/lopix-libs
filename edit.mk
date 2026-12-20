include Makefile

.PHONY: edit
edit: $(BUILD)/tests/edit/model
	$(ISOLATE) --chdir /tmp/home /suite/tests/edit/model
