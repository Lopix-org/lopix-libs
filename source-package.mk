include Makefile
.DEFAULT_GOAL := source-package
unexport AT_SPI_BUS_ADDRESS
PACKAGE := $(BUILD)/source-package
ifeq ($(MEMORY),full)
FLAGS += --no-proof-elision -g1
endif

# The consumer compiler sees only one application file, the extracted
# package and matching std. No default checkout or example search path.
.PHONY: source-package package-consumer package-metadata
$(PACKAGE):
	mkdir -p $@

package-consumer: | $(PACKAGE)
	$(eval override archive := $(shell mktemp -d $(abspath $(PACKAGE))/archive.XXXXXXXX))
	$(if $(archive),,$(error cannot allocate isolated archive directory))
	tar -cf $(PACKAGE)/src.tar src LICENSE NOTICE
	$(ISOLATE) --tmpfs /suite --bind "$(archive)" /out --chdir /tmp/home \
		--ro-bind "$(abspath $(PACKAGE))/src.tar" /src.tar /usr/bin/tar -xf /src.tar -C /out
	$(ISOLATE) --tmpfs /suite --bind "$(archive)" /out --chdir /tmp/home \
		--ro-bind "$(abspath $(FICSHC))" /ficshc --ro-bind "$(abspath $(FICSH_ROOT))/std" /std \
		--ro-bind "$(abspath tests/source_package/panel.fsc)" /tmp/home/main.fsc \
		--ro-bind "$(archive)/src" /src /ficshc -I /src -I / $(FLAGS) $(AUDIT) main.fsc -o /out/panel
	mv "$(archive)/panel" $(PACKAGE)/panel
	rm -r "$(archive)"

$(PACKAGE)/observer: tests/source_package/observer.fsc tests/keyed_access/reader.fsc source-package.mk
	mkdir -p $(@D)
	$(FICSHC) -I tests -I $(FICSH_ROOT) $(FLAGS) $(AUDIT) $< -o $@

source-package: package-metadata package-consumer $(PACKAGE)/observer $(BUILD)/tests/access/run $(BUILD)/tests/private $(BUILD)/tests/contracts/live
	$(ISOLATE) --chdir /tmp/home --setenv PATH /usr/bin --ro-bind "$(abspath $(SERVER))" /server \
		--ro-bind "$(abspath $(BUILD))/tests/access/run" /suite/tests/contracts/live \
		--ro-bind "$(abspath $(PACKAGE))" /suite/tests/access \
		/usr/bin/dbus-run-session -- /suite/tests/private

package-metadata:
	mkdir -p $(PACKAGE)
	cat $(wildcard src/lopix/*/*.fsc) > $(PACKAGE)/sources
	$(FICSHC) -I src -I $(FICSH_ROOT) $(FLAGS) $(AUDIT) tests/source_package/metadata.fsc -o $(PACKAGE)/metadata
	$(ISOLATE) --chdir /tmp/home /suite/source-package/metadata
