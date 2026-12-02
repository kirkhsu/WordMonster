.DEFAULT_GOAL := help

FLUTTER ?= flutter
PKG_NAME := word-monster
BINARY_NAME := word_monster
APP_ID := com.kirkhsu.wordmonster
MAINTAINER ?= WordMonster <dev@wordmonster.local>

IS_WIN_CMD := $(and $(filter Windows_NT,$(OS)),$(if $(MSYSTEM),,1))

ifdef IS_WIN_CMD
RAW_VERSION := $(patsubst version:%,%,$(firstword $(filter version:%,$(subst version: ,version:,$(strip $(file < pubspec.yaml))))))
ARCH := amd64
else
RAW_VERSION := $(shell awk '/^version:/ {print $$2; exit}' pubspec.yaml)
ARCH := $(shell dpkg --print-architecture 2>/dev/null || echo amd64)
endif
SEMVER := $(word 1,$(subst +, ,$(RAW_VERSION)))
DEB_VERSION := $(subst +,-,$(RAW_VERSION))
LINUX_ARCH := $(if $(filter arm64,$(ARCH)),arm64,x64)

LINUX_BUNDLE := build/linux/$(LINUX_ARCH)/release/bundle
DEB_STAGE := build/deb/$(PKG_NAME)_$(DEB_VERSION)_$(ARCH)
DEB_OUT := build/deb/$(PKG_NAME)_$(DEB_VERSION)_$(ARCH).deb

WEBOS_STAGE := build/webos/app
WEBOS_PKG_STAGE := build/webos/pkg
WEBOS_IPK := build/webos/$(APP_ID)_$(SEMVER)_all.ipk

.PHONY: help analyze test linux deb deb-install deb-purge web webos apk appbundle ios clean

help: ## 顯示可用指令與目前版本號
ifdef IS_WIN_CMD
	@powershell -NoProfile -Command "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; Write-Host 'WordMonster Build & Package (pubspec version: $(RAW_VERSION) -> deb: $(DEB_VERSION))'; Write-Host ''; Get-Content -Encoding UTF8 '$(firstword $(MAKEFILE_LIST))' | ForEach-Object { if ($$_ -match '^([a-zA-Z0-9_-]+):.*## (.*)$$') { Write-Host ('  {0,-14}' -f $$Matches[1]) -ForegroundColor Cyan -NoNewline; Write-Host (' ' + $$Matches[2]) } }"
else
	@echo "WordMonster Build & Package (pubspec version: $(RAW_VERSION) -> deb: $(DEB_VERSION))"
	@echo ""
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
endif

analyze: ## 執行靜態分析 (flutter analyze)
	$(FLUTTER) analyze

test: ## 執行全部測試 (flutter test)
	$(FLUTTER) test

linux: ## 編譯 Linux Release Bundle
	$(FLUTTER) build linux --release

deb: linux ## 編譯並打包 Linux .deb 安裝檔 (自動讀取 pubspec.yaml 版號)
	@rm -rf "$(DEB_STAGE)"
	@mkdir -p \
		"$(DEB_STAGE)/DEBIAN" \
		"$(DEB_STAGE)/opt/$(PKG_NAME)" \
		"$(DEB_STAGE)/usr/bin" \
		"$(DEB_STAGE)/usr/share/applications" \
		"$(DEB_STAGE)/usr/share/icons/hicolor/512x512/apps"
	@cp -a "$(LINUX_BUNDLE)/." "$(DEB_STAGE)/opt/$(PKG_NAME)/"
	@ln -s "/opt/$(PKG_NAME)/$(BINARY_NAME)" "$(DEB_STAGE)/usr/bin/$(BINARY_NAME)"
	@cp "linux/assets/app_icon.png" \
		"$(DEB_STAGE)/usr/share/icons/hicolor/512x512/apps/$(APP_ID).png"
	@sed "s|^Exec=.*|Exec=/usr/bin/$(BINARY_NAME)|" "linux/$(APP_ID).desktop" \
		> "$(DEB_STAGE)/usr/share/applications/$(APP_ID).desktop"
	@INSTALLED_SIZE=$$(du -sk "$(DEB_STAGE)/opt" "$(DEB_STAGE)/usr" | awk '{s+=$$1} END {print s}'); \
	{ \
		echo "Package: $(PKG_NAME)"; \
		echo "Version: $(DEB_VERSION)"; \
		echo "Section: education"; \
		echo "Priority: optional"; \
		echo "Architecture: $(ARCH)"; \
		echo "Installed-Size: $$INSTALLED_SIZE"; \
		echo "Maintainer: $(MAINTAINER)"; \
		echo "Depends: libgtk-3-0, libsecret-1-0, libgstreamer1.0-0, libgstreamer-plugins-base1.0-0, gstreamer1.0-plugins-good, speech-dispatcher | espeak-ng"; \
		echo "Description: WordMonster - English vocabulary trainer with FSRS & monster battles"; \
		echo " An English vocabulary learning app combining FSRS spaced repetition,"; \
		echo " Anki .apkg deck import, and collectible monster battles."; \
	} > "$(DEB_STAGE)/DEBIAN/control"
	@{ \
		echo "#!/bin/sh"; \
		echo "set -e"; \
		echo "update-desktop-database /usr/share/applications >/dev/null 2>&1 || true"; \
		echo "gtk-update-icon-cache -q /usr/share/icons/hicolor >/dev/null 2>&1 || true"; \
	} > "$(DEB_STAGE)/DEBIAN/postinst"
	@{ \
		echo "#!/bin/sh"; \
		echo "set -e"; \
		echo 'if [ "$$1" = "purge" ]; then'; \
		echo "  rm -rf /opt/$(PKG_NAME)"; \
		echo "fi"; \
		echo "update-desktop-database /usr/share/applications >/dev/null 2>&1 || true"; \
		echo "gtk-update-icon-cache -q /usr/share/icons/hicolor >/dev/null 2>&1 || true"; \
	} > "$(DEB_STAGE)/DEBIAN/postrm"
	@chmod 0755 "$(DEB_STAGE)/DEBIAN/postinst" "$(DEB_STAGE)/DEBIAN/postrm"
	@dpkg-deb --build --root-owner-group "$(DEB_STAGE)" "$(DEB_OUT)"
	@echo "Built: $(DEB_OUT)"

deb-install: ## 本機安裝已打包好的 .deb 檔
	@test -f "$(DEB_OUT)" || (echo "找不到 $(DEB_OUT)，請先執行 make deb" && exit 1)
	sudo apt install "./$(DEB_OUT)"

deb-purge: ## 完整移除系統內的 word-monster 套件 (不含個人資料)
	sudo apt purge "$(PKG_NAME)"

web: ## 編譯離線可用的 Flutter Web 版 (含 CanvasKit 與 sqlite3.wasm)
	$(FLUTTER) build web --release --no-web-resources-cdn --no-wasm-dry-run

webos: web ## 打包 LG webOS TV .ipk 安裝檔 (自動同步 pubspec.yaml 版號)
ifdef IS_WIN_CMD
	@powershell -NoProfile -ExecutionPolicy Bypass -File tool/package_webos.ps1 -AppId "$(APP_ID)" -Version "$(SEMVER)" -Maintainer "$(MAINTAINER)" -StageDir "$(WEBOS_STAGE)" -PkgStageDir "$(WEBOS_PKG_STAGE)" -OutputIpk "$(WEBOS_IPK)"
else
	@rm -rf "$(WEBOS_STAGE)" "$(WEBOS_PKG_STAGE)" "$(WEBOS_IPK)"
	@mkdir -p "$(WEBOS_STAGE)" build/webos
	@cp -a build/web/. "$(WEBOS_STAGE)/"
	@sed -i 's|<base href="/">|<base href="./">|' "$(WEBOS_STAGE)/index.html"
	@cp webos/icon.png webos/largeIcon.png webos/splashBackground.png "$(WEBOS_STAGE)/"
	@sed 's|"version": *"[^"]*"|"version": "$(SEMVER)"|' webos/appinfo.json > "$(WEBOS_STAGE)/appinfo.json"
	@if command -v ares-package >/dev/null 2>&1; then \
		ares-package --no-minify -o build/webos "$(WEBOS_STAGE)"; \
	else \
		mkdir -p "$(WEBOS_PKG_STAGE)/data/usr/palm/applications/$(APP_ID)" "$(WEBOS_PKG_STAGE)/control"; \
		cp -a "$(WEBOS_STAGE)/." "$(WEBOS_PKG_STAGE)/data/usr/palm/applications/$(APP_ID)/"; \
		INSTALLED_SIZE=$$(du -sk "$(WEBOS_PKG_STAGE)/data" | awk '{print $$1}'); \
		{ \
			echo "Package: $(APP_ID)"; \
			echo "Version: $(SEMVER)"; \
			echo "Section: misc"; \
			echo "Priority: optional"; \
			echo "Architecture: all"; \
			echo "Installed-Size: $$INSTALLED_SIZE"; \
			echo "Maintainer: $(MAINTAINER)"; \
			echo "Description: WordMonster for LG webOS TV"; \
			echo "webOS-Package-Format-Version: 2"; \
			echo "webOS-Packager-Version: 1.0.0"; \
		} > "$(WEBOS_PKG_STAGE)/control/control"; \
		printf "2.0\n" > "$(WEBOS_PKG_STAGE)/debian-binary"; \
		tar -czf "$(WEBOS_PKG_STAGE)/control.tar.gz" --owner=0 --group=0 -C "$(WEBOS_PKG_STAGE)/control" .; \
		tar -czf "$(WEBOS_PKG_STAGE)/data.tar.gz" --owner=0 --group=0 -C "$(WEBOS_PKG_STAGE)/data" .; \
		(cd "$(WEBOS_PKG_STAGE)" && ar rcs "../../../$(WEBOS_IPK)" debian-binary control.tar.gz data.tar.gz); \
	fi
	@echo "Built: $(WEBOS_IPK)"
endif

apk: ## 打包 Android Release APK
	$(FLUTTER) build apk --release

appbundle: ## 打包 Android Release AAB (Google Play 上架用)
	$(FLUTTER) build appbundle --release

ios: ## 編譯 iOS Release (不簽章，供後續 Xcode 封裝)
	$(FLUTTER) build ios --release --no-codesign

clean: ## 清除 build 與暫存檔
ifdef IS_WIN_CMD
	@powershell -NoProfile -Command "Remove-Item -Recurse -Force -ErrorAction SilentlyContinue build/deb, build/webos"
else
	rm -rf build/deb build/webos
endif
	$(FLUTTER) clean
