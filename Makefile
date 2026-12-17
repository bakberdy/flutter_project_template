.PHONY: help \
	config check \
	client-dev client-prod client-apk-dev client-apk-prod client-ios-dev client-ios-prod \
	client-xcode-dev client-xcode-prod client-identity client-icons client-splash \
	client-android-deploy-dev client-android-deploy-prod \
	client-ios-deploy-dev client-ios-deploy-prod \
	admin-dev admin-prod \
	widgetbook

# The Dart runner; CI runs `make DART=dart ...` because it has no fvm.
DART ?= fvm dart

.DEFAULT_GOAL := help

CLIENT_APP := apps/client_app
ADMIN_APP := apps/admin_app
CLIENT_FLAVORS := development production
WIDGETBOOK_APP := apps/widgetbook

CLIENT_CONFIG_DEVELOPMENT := ../../config/env/client/config.development.json
CLIENT_CONFIG_PRODUCTION := ../../config/env/client/config.production.json
ADMIN_CONFIG_DEVELOPMENT := ../../config/env/admin/config.development.json
ADMIN_CONFIG_PRODUCTION := ../../config/env/admin/config.production.json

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
	@echo "  make check            Run every validator: config freshness, ARB completeness and banned"
	@echo "                        words, hardcoded UI strings, design tokens, brand words"
	@echo "                        (release builds run it first)"
	@echo ""
	@echo "Client"
	@echo "  make client-dev       Run client app with development config"
	@echo "  make client-prod      Run client app with production config"
	@echo "  make client-apk-dev   Build debug APK with development config"
	@echo "  make client-apk-prod  Build release APK with production config"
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
	@echo "Admin"
	@echo "  make admin-dev        Run admin app with development config"
	@echo "  make admin-prod       Run admin app with production config"
	@echo ""
	@echo "Design system"
	@echo "  make widgetbook       Run the Widgetbook catalogue in Chrome"

config:
	$(DART) run tool/generation/apply_config.dart

check:
	$(DART) run tool/generation/apply_config.dart --check
	$(DART) run tool/validation/check_arb_completeness.dart
	$(DART) run tool/validation/check_hardcoded_ui_strings.dart
	$(DART) run tool/validation/check_design_tokens.dart
	$(DART) run tool/validation/check_brand.dart

client-dev:
	$(WARN_IF_CONFIG_STALE)
	cd $(CLIENT_APP) && flutter run --flavor development --dart-define-from-file=$(CLIENT_CONFIG_DEVELOPMENT) --dart-define-from-file=$(BRAND_DEVELOPMENT)

client-prod:
	$(WARN_IF_CONFIG_STALE)
	cd $(CLIENT_APP) && flutter run --flavor production --dart-define-from-file=$(CLIENT_CONFIG_PRODUCTION) --dart-define-from-file=$(BRAND_PRODUCTION)

client-apk-dev:
	$(WARN_IF_CONFIG_STALE)
	cd $(CLIENT_APP) && flutter build apk --debug --flavor development --dart-define-from-file=$(CLIENT_CONFIG_DEVELOPMENT) --dart-define-from-file=$(BRAND_DEVELOPMENT)

client-apk-prod: check
	cd $(CLIENT_APP) && flutter build apk --release --flavor production --dart-define-from-file=$(CLIENT_CONFIG_PRODUCTION) --dart-define-from-file=$(BRAND_PRODUCTION)

client-ios-dev:
	$(WARN_IF_CONFIG_STALE)
	cd $(CLIENT_APP) && flutter build ios --no-codesign --flavor development --dart-define-from-file=$(CLIENT_CONFIG_DEVELOPMENT) --dart-define-from-file=$(BRAND_DEVELOPMENT)

client-ios-prod: check
	cd $(CLIENT_APP) && flutter build ios --no-codesign --flavor production --dart-define-from-file=$(CLIENT_CONFIG_PRODUCTION) --dart-define-from-file=$(BRAND_PRODUCTION)

client-xcode-dev:
	$(WARN_IF_CONFIG_STALE)
	cd $(CLIENT_APP) && flutter build ios --config-only --flavor development --dart-define-from-file=$(CLIENT_CONFIG_DEVELOPMENT) --dart-define-from-file=$(BRAND_DEVELOPMENT)

client-xcode-prod: check
	cd $(CLIENT_APP) && flutter build ios --config-only --flavor production --dart-define-from-file=$(CLIENT_CONFIG_PRODUCTION) --dart-define-from-file=$(BRAND_PRODUCTION)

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

admin-dev:
	$(WARN_IF_CONFIG_STALE)
	cd $(ADMIN_APP) && flutter run --dart-define-from-file=$(ADMIN_CONFIG_DEVELOPMENT) --dart-define-from-file=$(BRAND_DEVELOPMENT)

admin-prod:
	$(WARN_IF_CONFIG_STALE)
	cd $(ADMIN_APP) && flutter run --dart-define-from-file=$(ADMIN_CONFIG_PRODUCTION) --dart-define-from-file=$(BRAND_PRODUCTION)

widgetbook:
	$(WARN_IF_CONFIG_STALE)
	cd $(WIDGETBOOK_APP) && flutter run -d chrome --dart-define-from-file=$(BRAND_DEVELOPMENT)
