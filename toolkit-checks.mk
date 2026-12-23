# Opt-in Libraries qualification. Each suite owns its compiler and sandbox flags.
# Serialize both levels, including multi-goal invocations sharing capture paths.
.NOTPARALLEL:
.PHONY: toolkit-checks toolkit-core toolkit-readers toolkit-matrix toolkit-rapid

toolkit-checks: toolkit-core toolkit-readers

toolkit-core:
	$(MAKE) -j1 check test smoke
	$(MAKE) -j1 -f typography.mk typography
	$(MAKE) -j1 -f icons.mk icons
	$(MAKE) -j1 -f roles.mk roles
	$(MAKE) -j1 -f theme.mk theme-sheet
	$(MAKE) -j1 -f ui-state.mk ui-state
	$(MAKE) -j1 -f edit.mk edit
	$(MAKE) -j1 -f ui-layout.mk ui-layout
	$(MAKE) -j1 -f fields.mk fields
	$(MAKE) -j1 -f field-input.mk field-input
	$(MAKE) -j1 -f field-selection.mk field-selection
	$(MAKE) -j1 -f selection.mk selection
	$(MAKE) -j1 -f routing.mk routing
	$(MAKE) -j1 -f collection.mk collection
	$(MAKE) -j1 -f choice.mk choice
	$(MAKE) -j1 -f commands.mk commands
	$(MAKE) -j1 -f command-cues.mk command-cues
	$(MAKE) -j1 -f popup-owner.mk popup-owner
	$(MAKE) -j1 -f menu.mk menu
	$(MAKE) -j1 -f menu-gallery.mk menu-gallery
	$(MAKE) -j1 -f menu-window.mk gallery-plain-1024x768
	$(MAKE) -j1 -f dialog.mk dialog
	$(MAKE) -j1 -f combo.mk combo
	$(MAKE) -j1 -f setting-rows.mk setting-rows
	$(MAKE) -j1 -f change-bar.mk change-bar
	$(MAKE) -j1 -f backing.mk gallery-plain-1024x768 GALLERY_CLIENT=tests/backing/live
	$(MAKE) -j1 -f sheet.mk sheet
	$(MAKE) -j1 -f access.mk access
	$(MAKE) -j1 -f keyed-access.mk keyed-access
	$(MAKE) -j1 -f accessible-text.mk accessible-text
	$(MAKE) -j1 -f accessible-values.mk accessible-values
	$(MAKE) -j1 -f accessible-selection.mk accessible-selection
	$(MAKE) -j1 -f editor.mk editor editor-owner editor-offline
	$(MAKE) -j1 -f popup-bounds.mk popup-bounds
	$(MAKE) -j1 -f menu-access.mk menu-access
	$(MAKE) -j1 -f sheet-access.mk sheet-access sheet-offline

toolkit-readers:
	$(MAKE) -j1 -f accessible-text.mk accessible-text-reader
	$(MAKE) -j1 -f accessible-values.mk accessible-values-reader
	$(MAKE) -j1 -f editor.mk editor-reader
	$(MAKE) -j1 -f sheet-access.mk sheet-reader

toolkit-matrix:
	$(MAKE) -j1 -f gallery-runner.mk gallery-matrix GALLERY_CLIENT=tests/combo/live
	$(MAKE) -j1 -f gallery-runner.mk gallery-matrix GALLERY_CLIENT=tests/menu/live
	$(MAKE) -j1 -f gallery-runner.mk gallery-matrix GALLERY_CLIENT=tests/menu_window/live
	$(MAKE) -j1 -f gallery-runner.mk gallery-matrix GALLERY_CLIENT=tests/popup_owner/live
	$(MAKE) -j1 -f gallery-runner.mk gallery-matrix GALLERY_CLIENT=tests/dialog/live
	$(MAKE) -j1 -f gallery-runner.mk gallery-matrix GALLERY_CLIENT=tests/choice/gallery
	$(MAKE) -j1 -f backing.mk gallery-matrix GALLERY_CLIENT=tests/backing/live

# Unsynchronized teardown is diagnostic only. Retain manager stderr.
toolkit-rapid:
	$(MAKE) -j1 -f combo-trace.mk gallery-matrix

# Standalone references allow partial coverage. Release requires all backends.
.PHONY: toolkit-release toolkit-inputs
toolkit-release: toolkit-inputs toolkit-checks toolkit-matrix
	$(MAKE) -j1 -f sheet-demo.mk demo-check sheet-demo demo-launch demo-access demo-reader gallery-matrix GALLERY_CLIENT=tests/sheet_demo/live
	$(MAKE) -j1 -f sheet-reflow.mk sheet-reflow GALLERY_CLIENT=tests/sheet_reflow/live
	$(MAKE) -j1 -f live-scale.mk live-scale
	$(MAKE) -j1 -f source-package.mk source-package
	$(MAKE) -j1 -f sheet-references.mk sheet-references

toolkit-inputs:
	test -x "$(or $(strip $(SERVER)),$(error missing SERVER))"
	test -x "$(or $(strip $(COMPOSITE)),$(error missing COMPOSITE))"
	test -x "$(or $(strip $(XCOMPMGR)),$(error missing XCOMPMGR))"
	test -x "$(or $(strip $(ORCA_ROOT)),$(error missing ORCA_ROOT))/usr/bin/orca"
