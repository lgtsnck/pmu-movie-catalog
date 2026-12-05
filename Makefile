# Movie Catalog — development and Android build tasks.
.DEFAULT_GOAL := help
.NOTPARALLEL:

ifeq ($(OS),Windows_NT)
SHELL := cmd.exe
.SHELLFLAGS := /D /C
FLUTTER ?= call flutter.bat
DART ?= call dart.bat
else
FLUTTER ?= flutter
DART ?= dart
endif

CONFIG := config/env.local.json
DEVICE ?=
DEVICE_ARG = $(if $(strip $(DEVICE)),-d $(DEVICE))

.PHONY: help doctor devices deps l10n dto icons diagrams format format-check analyze test check smoke run-mock run-tmdb apk-mock apk-tmdb clean

help:
	@echo Movie Catalog - available targets
	@echo   doctor        Check the Flutter environment
	@echo   devices       List connected devices
	@echo   deps          Resolve project dependencies
	@echo   l10n          Generate localization files
	@echo   dto           Generate JSON serializers
	@echo   icons         Generate Android launcher icons
	@echo   diagrams      Generate Mermaid class diagram
	@echo   format        Format Dart source files
	@echo   format-check  Check Dart formatting without changes
	@echo   analyze       Run static analysis
	@echo   test          Run automated tests
	@echo   check         Resolve dependencies, generate l10n, analyze and test
	@echo   smoke         Check the real TMDB API
	@echo   run-mock      Run with synthetic data
	@echo   run-tmdb      Run with local TMDB configuration
	@echo   apk-mock      Check and build a release APK without a token
	@echo   apk-tmdb      Check and build a local release APK with a token
	@echo   clean         Remove Flutter build artifacts

doctor:
	$(FLUTTER) doctor -v

devices:
	$(FLUTTER) devices

deps:
	$(FLUTTER) pub get

l10n:
	$(FLUTTER) gen-l10n

dto:
	$(DART) run build_runner build

icons:
	$(DART) run flutter_launcher_icons

diagrams:
	$(DART) pub global run diagram_dart:diagram_generator --input . --format mermaid --no-external --output-dir docs/diagrams/generated --prefix pmu_movie_catalog

format:
	$(DART) format lib test tool

format-check:
	$(DART) format --output=none --set-exit-if-changed lib test tool

analyze:
	$(FLUTTER) analyze

test:
	$(FLUTTER) test

check: deps l10n analyze test

$(CONFIG):
	$(error Missing $(CONFIG). Create it from config/env.example.json and supply your own TMDB token)

smoke: $(CONFIG)
	$(DART) run tool/tmdb_smoke.dart

run-mock:
	$(FLUTTER) run $(DEVICE_ARG) --dart-define=USE_MOCK_DATA=true

run-tmdb: $(CONFIG)
	$(FLUTTER) run $(DEVICE_ARG) --dart-define-from-file=$(CONFIG)

apk-mock: check
	$(FLUTTER) build apk --release --dart-define=USE_MOCK_DATA=true

apk-tmdb: $(CONFIG) check
	$(FLUTTER) build apk --release --dart-define-from-file=$(CONFIG)

clean:
	$(FLUTTER) clean
