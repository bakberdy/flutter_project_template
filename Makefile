.PHONY: help \
	config check \
	client-dev client-prod client-apk-dev client-apk-prod client-ios-dev client-ios-prod \
	client-xcode-dev client-xcode-prod client-identity client-icons client-splash \
	client-android-deploy-dev client-android-deploy-prod \
	client-ios-deploy-dev client-ios-deploy-prod \
	widgetbook

# The Dart and Flutter runners; CI runs `make DART=dart FLUTTER=flutter ...`
# because it has no fvm.
DART ?= fvm dart
FLUTTER ?= fvm flutter

# `make client-dev DEVICE=<id>` runs on one device; `fvm flutter devices` lists
# the ids. Without it Flutter picks the only connected device and stops when
# there are several.
DEVICE ?=
DEVICE_FLAG := $(if $(DEVICE),-d $(DEVICE),)

# `make client-dev TARGET=<file>` runs another entry point of the app, such as
# dev/sample_backend_main.dart (docs/keycloak.md).
TARGET ?=
TARGET_FLAG := $(if $(TARGET),-t $(TARGET),)

# Whether an Android build has Google services: `gms` (Google Play: Firebase
# push, Google sign-in) or `no-gms` (devices without Google services). It
# picks the SERVICES flavor of the Gradle build and passes the same value as
# --dart-define=SERVICES, which Env.services reads; Gradle stops a build whose
# two values differ. iOS builds are always gms.
# `make client-apk-dev SERVICES=no-gms`.
SERVICES ?= gms
ifeq ($(SERVICES),gms)
ANDROID_SERVICES_FLAVOR := Gms
else ifeq ($(SERVICES),no-gms)
ANDROID_SERVICES_FLAVOR := Nogms
else
$(error SERVICES must be gms or no-gms, not '$(SERVICES)')
endif
ANDROID_SERVICES := --dart-define=SERVICES=$(SERVICES)
IOS_SERVICES := --dart-define=SERVICES=gms

# The platform `make client-dev` and `make client-prod` run on: android
# (default) or ios. Flutter cannot tell it from the device, and the two name
# their flavors differently (Android `developmentGms`, iOS `development`).
PLATFORM ?= android
ifeq ($(PLATFORM),android)
RUN_FLAVOR_SUFFIX := $(ANDROID_SERVICES_FLAVOR)
RUN_SERVICES := $(ANDROID_SERVICES)
else ifeq ($(PLATFORM),ios)
RUN_FLAVOR_SUFFIX :=
RUN_SERVICES := $(IOS_SERVICES)
else
$(error PLATFORM must be android or ios, not '$(PLATFORM)')
endif

.DEFAULT_GOAL := help

CLIENT_APP := apps/client_app
CLIENT_FLAVORS := development production
WIDGETBOOK_APP := apps/widgetbook

CLIENT_CONFIG_DEVELOPMENT := ../../config/env/client/config.development.json
CLIENT_CONFIG_PRODUCTION := ../../config/env/client/config.production.json

# The brand values of a flavor (config/brand/brand.<flavor>.json). BrandConfig
# reads them as defines, so every run, build and test passes them next to the
# env file. The two files must not share a key (apply_config.dart checks it).
BRAND_DEVELOPMENT := ../../config/brand/brand.development.json
BRAND_PRODUCTION := ../../config/brand/brand.production.json

# Run and build targets only warn when the generated native files are older
# than the brand files; they never regenerate (`make config` does).
define WARN_IF_CONFIG_STALE
-@$(DART) run tool/generation/apply_config.dart --check >/dev/null || echo "WARNING: generated native config is stale (a brand file was edited without 'make config'); builds use the old values. Run 'make config'."
endef

help:
	@echo "Flutter project template commands"
	@echo ""
	@echo "Config and quality"
	@echo "  make config           Write the native files that hold a brand value from config/brand/brand.<flavor>.json"
	@echo "  make check            Run every validator: config freshness, ARB completeness,"
	@echo "                        hardcoded UI strings, design tokens, brand words"
	@echo "                        (release builds run it first)"
	@echo ""
	@echo "Client"
	@echo "  make client-dev       Run client app with development config (DEVICE=<id> picks the device,"
	@echo "                        PLATFORM=android|ios the platform, SERVICES=gms|no-gms the Android build,"
	@echo "                        TARGET=<file> another entry point)"
	@echo "  make client-prod      Run client app with production config (same options)"
	@echo "  make client-apk-dev   Build debug APK with development config (SERVICES=gms|no-gms)"
	@echo "  make client-apk-prod  Build release APK with production config (SERVICES=gms|no-gms)"
	@echo "  make client-ios-dev   Build iOS simulator app with development config"
	@echo "  make client-ios-prod  Build iOS simulator app with production config"
	@echo "  make client-xcode-dev   Prepare Xcode to build the development flavor"
	@echo "  make client-xcode-prod  Prepare Xcode to build the production flavor"
	@echo "  make client-identity  Regenerate icons and splash from config/brand/client/"
	@echo "  make client-icons     Generate Android and iOS icons for both flavors"
	@echo "  make client-splash    Generate Android and iOS splash screens for both flavors"
	@echo "  make client-android-deploy-dev|prod   Upload AAB with Fastlane"
	@echo "  make client-ios-deploy-dev|prod       Upload IPA to TestFlight with Fastlane (SPM)"
	@echo ""
	@echo "Design system"
	@echo "  make widgetbook       Run the Widgetbook catalogue in Chrome (phone and iPad frames)"

config:
	$(DART) run tool/generation/apply_config.dart

check:
	$(DART) run tool/generation/apply_config.dart --check
	$(DART) run tool/validation/check_arb_completeness.dart
	$(DART) run tool/validation/check_hardcoded_ui_strings.dart
	$(DART) run tool/validation/check_design_tokens.dart
	$(DART) run tool/validation/check_brand.dart
	$(DART) run tool/validation/check_leftovers.dart
	$(DART) run tool/validation/check_vocabulary.dart --strict
	$(DART) run tool/validation/check_bloc_providers.dart --strict

client-dev:
	$(WARN_IF_CONFIG_STALE)
	cd $(CLIENT_APP) && $(FLUTTER) run $(DEVICE_FLAG) $(TARGET_FLAG) --flavor development$(RUN_FLAVOR_SUFFIX) $(RUN_SERVICES) --dart-define-from-file=$(CLIENT_CONFIG_DEVELOPMENT) --dart-define-from-file=$(BRAND_DEVELOPMENT)

client-prod:
	$(WARN_IF_CONFIG_STALE)
	cd $(CLIENT_APP) && $(FLUTTER) run $(DEVICE_FLAG) --flavor production$(RUN_FLAVOR_SUFFIX) $(RUN_SERVICES) --dart-define-from-file=$(CLIENT_CONFIG_PRODUCTION) --dart-define-from-file=$(BRAND_PRODUCTION)

client-apk-dev:
	$(WARN_IF_CONFIG_STALE)
	cd $(CLIENT_APP) && $(FLUTTER) build apk --debug --flavor development$(ANDROID_SERVICES_FLAVOR) $(ANDROID_SERVICES) --dart-define-from-file=$(CLIENT_CONFIG_DEVELOPMENT) --dart-define-from-file=$(BRAND_DEVELOPMENT)

client-apk-prod: check
	cd $(CLIENT_APP) && $(FLUTTER) build apk --release --flavor production$(ANDROID_SERVICES_FLAVOR) $(ANDROID_SERVICES) --dart-define-from-file=$(CLIENT_CONFIG_PRODUCTION) --dart-define-from-file=$(BRAND_PRODUCTION)

client-ios-dev:
	$(WARN_IF_CONFIG_STALE)
	cd $(CLIENT_APP) && $(FLUTTER) build ios --no-codesign --flavor development $(IOS_SERVICES) --dart-define-from-file=$(CLIENT_CONFIG_DEVELOPMENT) --dart-define-from-file=$(BRAND_DEVELOPMENT)

client-ios-prod: check
	cd $(CLIENT_APP) && $(FLUTTER) build ios --no-codesign --flavor production $(IOS_SERVICES) --dart-define-from-file=$(CLIENT_CONFIG_PRODUCTION) --dart-define-from-file=$(BRAND_PRODUCTION)

client-xcode-dev:
	$(WARN_IF_CONFIG_STALE)
	cd $(CLIENT_APP) && $(FLUTTER) build ios --config-only --flavor development $(IOS_SERVICES) --dart-define-from-file=$(CLIENT_CONFIG_DEVELOPMENT) --dart-define-from-file=$(BRAND_DEVELOPMENT)

client-xcode-prod: check
	cd $(CLIENT_APP) && $(FLUTTER) build ios --config-only --flavor production $(IOS_SERVICES) --dart-define-from-file=$(CLIENT_CONFIG_PRODUCTION) --dart-define-from-file=$(BRAND_PRODUCTION)

client-identity: client-icons client-splash

# flutter_launcher_icons only finds flavor configs named
# flutter_launcher_icons-<flavor>.yaml in the app folder, so the configs from
# config/brand/client/<flavor>/ are copied there for the run and always removed.
# The package also rewrites ASSETCATALOG_COMPILER_APPICON_NAME in the Xcode
# project, which the identity xcconfig already sets, so the project file
# is restored after every run, also when the run fails.
CLIENT_PBXPROJ := ios/Runner.xcodeproj/project.pbxproj

client-icons:
	cd $(CLIENT_APP) && \
	cp $(CLIENT_PBXPROJ) $(CLIENT_PBXPROJ).icons-backup && \
	trap 'mv -f $(CLIENT_PBXPROJ).icons-backup $(CLIENT_PBXPROJ); rm -f $(addprefix flutter_launcher_icons-,$(addsuffix .yaml,$(CLIENT_FLAVORS)))' EXIT && \
	$(foreach flavor,$(CLIENT_FLAVORS),cp ../../config/brand/client/$(flavor)/flutter_launcher_icons.yaml flutter_launcher_icons-$(flavor).yaml && ) \
	$(DART) run flutter_launcher_icons

client-splash:
	cd $(CLIENT_APP) && \
	$(foreach flavor,$(CLIENT_FLAVORS),$(DART) run flutter_native_splash:create --path=../../config/brand/client/$(flavor)/flutter_native_splash.yaml --flavor=$(flavor) && ) \
	true

client-android-deploy-dev: check
	cd $(CLIENT_APP)/android && bundle exec fastlane beta_development

client-android-deploy-prod: check
	cd $(CLIENT_APP)/android && bundle exec fastlane beta_production

client-ios-deploy-dev: check
	cd $(CLIENT_APP)/ios && bundle exec fastlane beta_development

client-ios-deploy-prod: check
	cd $(CLIENT_APP)/ios && bundle exec fastlane beta_production

widgetbook:
	$(WARN_IF_CONFIG_STALE)
	cd $(WIDGETBOOK_APP) && $(FLUTTER) run -d chrome --dart-define-from-file=$(BRAND_DEVELOPMENT)
