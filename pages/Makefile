.DEFAULT_GOAL := all
.DELETE_ON_ERROR:

SOURCE_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
BUILD_DIR ?= $(SOURCE_DIR)/build
CACHE_DIR ?= $(SOURCE_DIR)/.cache
DIRECTORY ?= $(BUILD_DIR)/public
PORT ?= 8000
GUILE ?= guile
HOOT ?= hoot
TAILWINDCSS ?= tailwindcss
PKG_CONFIG ?= pkg-config
CFLAGS ?= -O2 -g
SOURCE_REVISION ?=
PACKAGES ?=
MANUAL ?= $(BUILD_DIR)/manual
MAKEINFO ?= makeinfo
SYSTEM ?=
export MAKEINFO
REFERENCE ?=
WEBFONTS_DIR ?=
IMAGE_BASE_URL ?=
ASSETS_BASE_URL ?=
PREVIEW_STATE ?=
export PACKAGES WEBFONTS_DIR

override BUILD_DIR := $(abspath $(BUILD_DIR))
override CACHE_DIR := $(abspath $(CACHE_DIR))
override REFERENCE := $(if $(REFERENCE),$(abspath $(REFERENCE)))
override PREVIEW_STATE := $(if $(PREVIEW_STATE),$(abspath $(PREVIEW_STATE)))
BIN := $(BUILD_DIR)/bin
WEB := $(BUILD_DIR)/web
INPUTS := $(BUILD_DIR)/inputs
PAGE_MODULES := $(SOURCE_DIR)/module/pages
SCHEME = $(GUILE) --no-auto-compile -L "$(SOURCE_DIR)/module"
FONT_LIBS = pangocairo pangofc fontconfig cairo freetype2 glib-2.0 libwebp
CATALOG ?= $(INPUTS)/catalog.json
FONT_INPUTS ?= $(INPUTS)/fonts.json

BROWSER_ASSETS := $(strip $(file <$(SOURCE_DIR)/etc/browser-assets))
TEMPLATES := index.html notices-dialog.html startup-head.html
HOOT_FILES := $(filter %.wasm reflect.js,$(BROWSER_ASSETS))
HOOT_ASSETS := $(addprefix $(WEB)/,$(HOOT_FILES))
COPY_FILES := $(filter-out $(HOOT_FILES),$(filter %.js %.svg,$(BROWSER_ASSETS)))
STATIC_ASSETS := $(addprefix $(WEB)/,$(TEMPLATES) $(COPY_FILES))
# The interface target prepares fonts.css and optional purchased fonts.
ASSETS := $(addprefix $(WEB)/,$(filter-out fonts.css,$(BROWSER_ASSETS)) \
	$(TEMPLATES))
NATIVE := $(BIN)/font-info $(BIN)/render-font-samples
SCHEME_ENV = FONT_PAGES_DATA="$(SOURCE_DIR)/etc" FONT_PAGES_WEB="$(WEB)" \
	FONT_PAGES_INSPECTOR="$(BIN)/font-info" \
	FONT_PAGES_RENDERER="$(BIN)/render-font-samples"

.PHONY: all check check-dirs check-manual clean clean-cache inputs interface
.PHONY: manual serve FORCE

ifeq ($(strip $(PREVIEW_STATE)),)
all: $(NATIVE) $(ASSETS) inputs manual interface
	$(SCHEME_ENV) $(SCHEME) "$(SOURCE_DIR)/build-aux/build.scm" \
	  "$(SOURCE_DIR)" "$(BUILD_DIR)" "$(CACHE_DIR)" \
	  "$(CATALOG)" "$(FONT_INPUTS)" "$(SOURCE_REVISION)" \
	  "$(abspath $(MANUAL))" "$(IMAGE_BASE_URL)" "" "$(ASSETS_BASE_URL)"
else
USER_CATALOG := \
	$(if $(filter-out file,$(origin CATALOG)),$(strip $(CATALOG)))
PREVIEW_CATALOG := \
	$(or $(USER_CATALOG),$(REFERENCE),$(BUILD_DIR)/reference.json)
ifneq ($(filter all,$(or $(MAKECMDGOALS),all)),)
ifneq ($(strip $(PACKAGES)),)
$(error PACKAGES cannot be combined with PREVIEW_STATE)
endif
ifneq ($(origin FONT_INPUTS),file)
ifneq ($(strip $(FONT_INPUTS)),)
$(error FONT_INPUTS cannot be combined with PREVIEW_STATE)
endif
endif
ifeq ($(strip $(IMAGE_BASE_URL)),)
$(error IMAGE_BASE_URL is required with PREVIEW_STATE)
endif
ifneq ($(origin MANUAL),file)
ifeq ($(strip $(REFERENCE)),)
ifeq ($(USER_CATALOG),)
$(error Set REFERENCE or CATALOG with PREVIEW_STATE and MANUAL)
endif
endif
endif
endif
all: $(ASSETS) manual interface
	FONT_PAGES_DATA="$(SOURCE_DIR)/etc" FONT_PAGES_WEB="$(WEB)" \
	  $(SCHEME) "$(SOURCE_DIR)/build-aux/build.scm" \
	  "$(SOURCE_DIR)" "$(BUILD_DIR)" "$(CACHE_DIR)" \
	  "$(PREVIEW_CATALOG)" "" "$(SOURCE_REVISION)" \
	  "$(abspath $(MANUAL))" "$(IMAGE_BASE_URL)" "$(PREVIEW_STATE)" \
	  "$(ASSETS_BASE_URL)"
endif

manual: | $(BUILD_DIR)
ifeq ($(origin MANUAL),file)
	$(SCHEME) "$(SOURCE_DIR)/build-aux/manual.scm" \
	  "$(SOURCE_DIR)" "$(BUILD_DIR)" "$(REFERENCE)" \
	  "$(SOURCE_REVISION)" "$(SYSTEM)"
else
	test -r "$(MANUAL)/navigation.json"
endif

check-manual: manual
	$(SCHEME) "$(SOURCE_DIR)/build-aux/check-manual.scm" "$(MANUAL)"

interface: | $(WEB)
	$(SCHEME) "$(SOURCE_DIR)/build-aux/fonts.scm" "$(WEB)"

inputs: | $(INPUTS)
ifeq ($(origin CATALOG)$(origin FONT_INPUTS),filefile)
	$(SCHEME) "$(SOURCE_DIR)/build-aux/inputs.scm" \
	  "$(SOURCE_DIR)/.." "$(INPUTS)"
else ifeq ($(origin CATALOG),file)
	$(error Set CATALOG and FONT_INPUTS together)
else ifeq ($(origin FONT_INPUTS),file)
	$(error Set CATALOG and FONT_INPUTS together)
else
ifneq ($(strip $(PACKAGES)),)
	$(error PACKAGES cannot be combined with CATALOG and FONT_INPUTS)
endif
	test -r "$(CATALOG)" && test -r "$(FONT_INPUTS)"
endif

$(BUILD_DIR) $(BIN) $(WEB) $(INPUTS) $(BUILD_DIR)/test: | check-dirs
	mkdir -p "$@"

$(BUILD_DIR)/native.settings: FORCE | $(BUILD_DIR)
	$(PKG_CONFIG) --atleast-version=2.66 glib-2.0
	$(SCHEME) "$(SOURCE_DIR)/build-aux/settings.scm" "$@" \
	  "$(CC)" "$(CPPFLAGS)" "$(CFLAGS)" "$(LDFLAGS)" \
	  "$$(command -v $(CC))" \
	  "$$($(PKG_CONFIG) --cflags --libs $(FONT_LIBS))"

$(BIN)/font-info: $(SOURCE_DIR)/src/font-info.c \
	$(BUILD_DIR)/native.settings | $(BIN)
	$(CC) $(CPPFLAGS) $(CFLAGS) -Wall -Wextra \
	  $$($(PKG_CONFIG) --cflags $(FONT_LIBS)) "$<" \
	  $(LDFLAGS) $$($(PKG_CONFIG) --libs $(FONT_LIBS)) -lm -o "$@"

$(BIN)/render-font-samples: $(SOURCE_DIR)/src/render-samples.c \
	$(SOURCE_DIR)/src/webp-image.c $(SOURCE_DIR)/src/webp-image.h \
	$(BUILD_DIR)/native.settings | $(BIN)
	$(CC) $(CPPFLAGS) $(CFLAGS) -Wall -Wextra \
	  $$($(PKG_CONFIG) --cflags $(FONT_LIBS)) \
	  "$<" "$(SOURCE_DIR)/src/webp-image.c" \
	  $(LDFLAGS) $$($(PKG_CONFIG) --libs $(FONT_LIBS)) -lm -o "$@"

$(BIN)/image-fixtures: $(SOURCE_DIR)/test/image-fixtures.c \
	$(SOURCE_DIR)/src/webp-image.c $(SOURCE_DIR)/src/webp-image.h \
	$(BUILD_DIR)/native.settings | $(BIN)
	$(CC) $(CPPFLAGS) $(CFLAGS) -Wall -Wextra -I"$(SOURCE_DIR)/src" \
	  $$($(PKG_CONFIG) --cflags $(FONT_LIBS)) \
	  "$<" "$(SOURCE_DIR)/src/webp-image.c" \
	  $(LDFLAGS) $$($(PKG_CONFIG) --libs $(FONT_LIBS)) -lm -o "$@"

$(BUILD_DIR)/web.settings: FORCE | $(BUILD_DIR)
	$(SCHEME) "$(SOURCE_DIR)/build-aux/settings.scm" "$@" \
	  "$(HOOT)" "$(TAILWINDCSS)" "$(DAISYUI)" "$(DAISYUI_THEME)" \
	  "$$(command -v $(HOOT))" "$$(command -v $(TAILWINDCSS))" \
	  "$(UI_FONT_REGULAR)" "$(UI_FONT_MEDIUM)" "$(UI_FONT_LICENSE)"

$(HOOT_ASSETS) &: $(SOURCE_DIR)/web/main.scm \
	$(wildcard $(SOURCE_DIR)/web/catalog/*.scm) \
	$(BUILD_DIR)/web.settings | $(WEB)
	$(HOOT) compile -L "$(SOURCE_DIR)/web" --bundle -o "$(WEB)/main.wasm" "$<"

$(STATIC_ASSETS): $(WEB)/%: $(SOURCE_DIR)/web/% | $(WEB)
	cp -f "$<" "$@"

$(WEB)/input.css: $(SOURCE_DIR)/web/style.css $(SOURCE_DIR)/Makefile \
	$(SOURCE_DIR)/build-aux/substitute.scm $(BUILD_DIR)/web.settings | $(WEB)
	test -r "$(DAISYUI)" && test -r "$(DAISYUI_THEME)"
	$(SCHEME) "$(SOURCE_DIR)/build-aux/substitute.scm" \
	  "$<" "$@" HTML_SOURCE "$(SOURCE_DIR)/web/index.html" \
	  NOTICES_SOURCE "$(SOURCE_DIR)/web/notices-dialog.html" \
	  SCHEME_SOURCE "$(SOURCE_DIR)/web/main.scm" \
	  PREVIEW_PAGE_SOURCE "$(PAGE_MODULES)/preview/page.scm" \
	  LAYOUT_SOURCE "$(PAGE_MODULES)/presentation/layout.scm" \
	  MANUAL_SOURCE "$(PAGE_MODULES)/manual/page.scm" \
	  DAISYUI "$(DAISYUI)" DAISYUI_THEME "$(DAISYUI_THEME)"

$(WEB)/style.css: $(WEB)/input.css $(SOURCE_DIR)/web/index.html \
	$(SOURCE_DIR)/web/notices-dialog.html \
	$(SOURCE_DIR)/web/main.scm \
	$(PAGE_MODULES)/preview/page.scm \
	$(PAGE_MODULES)/presentation/layout.scm \
	$(PAGE_MODULES)/manual/page.scm $(DAISYUI) $(DAISYUI_THEME)
	$(TAILWINDCSS) -i "$<" -o "$@" --minify

$(WEB)/yuyang-regular.ttf: $(UI_FONT_REGULAR) \
	$(BUILD_DIR)/web.settings | $(WEB)
	cp -f "$(UI_FONT_REGULAR)" "$@"

$(WEB)/yuyang-medium.ttf: $(UI_FONT_MEDIUM) \
	$(BUILD_DIR)/web.settings | $(WEB)
	cp -f "$(UI_FONT_MEDIUM)" "$@"

$(WEB)/tsanger-license.pdf: $(UI_FONT_LICENSE) \
	$(BUILD_DIR)/web.settings | $(WEB)
	cp -f "$(UI_FONT_LICENSE)" "$@"

check: $(NATIVE) $(ASSETS) $(BIN)/image-fixtures interface | $(BUILD_DIR)/test
	cd "$(BUILD_DIR)/test" && TMPDIR="$(BUILD_DIR)/test" \
	  GUILE="$(GUILE)" $(SCHEME_ENV) \
	  FONT_PAGES_IMAGE_FIXTURES="$(BIN)/image-fixtures" \
	  FONT_PAGES_FIXTURES="$(SOURCE_DIR)/test/fixtures/fonts" \
	  FONT_PAGES_SOURCE="$(SOURCE_DIR)" \
	  $(SCHEME) "$(SOURCE_DIR)/test/publication.scm"
	cd "$(BUILD_DIR)/test" && TMPDIR="$(BUILD_DIR)/test" \
	  $(SCHEME) "$(SOURCE_DIR)/test/server.scm"

serve:
	$(SCHEME) "$(SOURCE_DIR)/build-aux/serve.scm" "$(DIRECTORY)" "$(PORT)"

check-dirs:
	$(SCHEME) "$(SOURCE_DIR)/build-aux/directories.scm" check \
	  "$(SOURCE_DIR)" "$(BUILD_DIR)" "$(CACHE_DIR)" \
	  "$(BIN)" "$(WEB)" "$(INPUTS)" "$(BUILD_DIR)/test"

clean:
	$(SCHEME) "$(SOURCE_DIR)/build-aux/directories.scm" clean-build \
	  "$(SOURCE_DIR)" "$(BUILD_DIR)"

clean-cache:
	$(SCHEME) "$(SOURCE_DIR)/build-aux/directories.scm" clean-cache \
	  "$(SOURCE_DIR)" "$(CACHE_DIR)"
