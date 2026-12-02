# WordMonster

WordMonster 是一款英文單字學習 App，用 **FSRS 間隔重複**排程複習，再加上**怪獸戰鬥**小遊戲提高學習動機。目標使用者是母語為中文、想背英文單字的學生與上班族。

- 平台：Flutter（iOS / Android / Android TV / Linux 桌面 / Web & LG webOS TV，支援淺色與深色主題）
- 資料：離線優先；原生平台存在本機 SQLite 並以 SQLite3MultipleCiphers 加密，Web／webOS 則使用 `sqlite3.wasm` + IndexedDB 持久化；沒有帳號，也沒有雲端同步

## 功能

| 模組 | 說明 |
|---|---|
| 卡組管理 | 建立、編輯、刪除與搜尋單字卡（單字、詞性、中文釋義、例句、音標） |
| Anki 匯入 | 匯入 `.apkg` 卡組（含音訊），可即時預覽與對應欄位，重複單字依策略略過或覆蓋 |
| 學習 / 複習 | 翻卡後自評 Again / Hard / Good / Easy，依 FSRS 計算下次複習時間 |
| 每日複習 | 今日到期的卡片加上每日新卡上限；另有弱點練習（錯題本） |
| 怪獸戰鬥 | 四選一選擇題，答對攻擊怪獸、答錯扣血；作答結果會回寫 SRS 排程 |
| 遊戲化 | 經驗值、等級、怪獸圖鑑收集與怪獸屬性檢視 |
| 進度統計 | 每日學習數、連續天數（Streak）、熟練度分佈、週／月到期預測與歷史紀錄 |
| 語音與其他 | 單字與例句離線發音（匯入音檔優先，無音檔時退回平台 TTS）、每日複習提醒、學習資料備份匯出與還原 |
| 大螢幕 / Android TV | 支援 Leanback 啟動器與 16:9 TV Banner；寬螢幕自動切換左側 `NavigationRail`、雙欄儀表板與雙欄對戰舞台，並支援遙控器 D-Pad 焦點外框與快捷鍵（確定鍵翻卡／繼續、數字鍵 `1–4` 評分與作答） |

完整需求請見 [`docs/01-srs.md`](docs/01-srs.md)。

## 架構

採 Clean Architecture，展示層使用 BLoC，依賴方向由外向內，Domain 層不依賴任何框架。

```
lib/
├── domain/          # Pure business logic: card, deck, review, srs, scheduling,
│                    # progress, learner, monster, battle, import, shared
├── application/     # Use cases and ports (interfaces implemented by infrastructure)
├── infrastructure/  # drift/sqlite persistence, FSRS adapter, Anki importer (ACL),
│                    # audio/TTS (flutter_tts & Linux CLI speech), notifications,
│                    # backup, secure storage, word bank
├── presentation/    # Material 3 theme & screens/BLoCs: theme, today, study, deck,
│                    # import, battle, collection, monster, progress, backup, settings
├── app/             # App root, home shell and dependency injection (get_it)
└── l10n/            # ARB files and generated localizations
assets/
├── icon/                   # Master 1024x1024 app icon, adaptive foreground & monochrome glyph
├── monsters/species.json   # Monster species definitions
└── word_bank/index.json    # Built-in word bank index
```

設計文件：

| 文件 | 內容 |
|---|---|
| [`docs/01-srs.md`](docs/01-srs.md) | 需求規格與高階架構 |
| [`docs/02-ooa.md`](docs/02-ooa.md) | 物件導向分析（領域模型、業務規則） |
| [`docs/03-ood.md`](docs/03-ood.md) | 物件導向設計（類別、介面、設計模式） |
| [`docs/04-oop.md`](docs/04-oop.md) | 物件導向實作（實作步驟與驗證紀錄） |
| [`docs/05-review.md`](docs/05-review.md) | 架構審查與重構 |

## 開發環境

- Flutter stable，Dart SDK `^3.10.0`（目前在 Flutter 3.50.1 / Dart 3.14.0 上驗證過）
- Linux 桌面開發與執行相依套件（Ubuntu / Debian）：

	```bash
	sudo apt install libsecret-1-dev gstreamer1.0-plugins-good speech-dispatcher
	```

	- `libsecret-1-dev`：保存加密資料庫金鑰
	- `gstreamer1.0-plugins-good`：播放匯入的 MP3 音檔（`audioplayers`）
	- 離線語音合成：Linux 會自動依序偵測本機引擎 **`pico2wave` → `spd-say` → `espeak-ng` → `espeak`**。預設透過 `speech-dispatcher`（`spd-say`）即可發音；若希望英文發音更自然，可選裝 `sudo apt install libttspico-utils`（`pico2wave`，位在 `multiverse` / `non-free` 套件庫）。

## 快速開始

```bash
flutter pub get

# Regenerate drift code after changing tables (app_database.g.dart)
dart run build_runner build --delete-conflicting-outputs

# Regenerate localizations after editing lib/l10n/app_zh.arb
flutter gen-l10n

flutter run
```

## 打包與發佈

專案根目錄提供 [`Makefile`](Makefile) 管理建置與跨平台打包，版本號統一從 [`pubspec.yaml`](pubspec.yaml) 的 `version:` 讀取（發版前更新 `MAJOR.MINOR.PATCH+BUILD`，`.deb` 會自動轉為 `MAJOR.MINOR.PATCH-BUILD`）：

```bash
make             # 顯示所有可用指令與目前版本號
make deb         # 編譯 Linux Release 並封裝為 build/deb/word-monster_<版號>_<架構>.deb
make deb-install # 本機安裝剛打包好的 .deb（會自動補齊執行期相依套件）
make deb-purge   # 移除系統安裝的 word-monster 套件
make web         # 編譯離線可用的 Flutter Web 版（含 CanvasKit 與 sqlite3.wasm）
make webos       # 封裝 LG webOS TV 安裝檔 build/webos/com.kirkhsu.wordmonster_<版號>_all.ipk
make apk         # 打包 Android Release APK
make appbundle   # 打包 Android Release AAB
make ios         # 編譯 iOS Release（不簽章）
```

> **Linux 移除個人資料說明**：`sudo apt purge word-monster` 依 Debian 規範只會移除系統套件檔案（`/opt/word-monster`、桌面啟動器與圖示），保留使用者家目錄資料。若要連同學習紀錄徹底清空，請一併移除 `~/.local/share/com.kirkhsu.wordmonster` 與 GNOME Keyring 內的 `word_monster.db_key.v1` 金鑰。
>
> **LG webOS TV 安裝方式**：開啟電視開發者模式後，透過 LG CLI 安裝並啟動：
> ```bash
> ares-install --device <tv-name> build/webos/com.kirkhsu.wordmonster_*.ipk
> ares-launch --device <tv-name> com.kirkhsu.wordmonster
> ```
> （若電腦有安裝 `@webos-tools/cli`，`make webos` 會優先使用 `ares-package`；未安裝時會自動以系統 `ar` + `tar` 產出相容的 webOS IPK v2 套件。註：Web／webOS 端不支援本機 `.apkg` 匯入、檔案備份與排程提醒，語音合成使用瀏覽器 Web Speech API。）

## 測試

```bash
# Static analysis & unit / widget tests
make analyze
make test

# Skip tests that need third-party decks in apkgs/
flutter test --exclude-tags integration
```

部分測試會用到第三方 Anki 卡組（例如 `apkgs/GRE.apkg`）。這些檔案有著作權，所以不放進版本控制（`/apkgs/` 已列在 `.gitignore`）；找不到檔案時，相關測試會自動略過。

整合測試在真機或桌面上執行，使用真實的外掛與加密資料庫：

```bash
flutter test integration_test/battle_flow_test.dart -d linux
flutter test integration_test/app_flow_test.dart -d linux --dart-define=APKG_PATH=/abs/path/GRE.apkg
flutter test integration_test/backup_flow_test.dart -d linux --dart-define=APKG_PATH=/abs/path/GRE.apkg
```

## 安全性

- 資料庫以 SQLite3MultipleCiphers 加密（`pubspec.yaml` 的 `hooks.user_defines.sqlite3.source: sqlite3mc`）
- 加密金鑰透過 `flutter_secure_storage` 存放（Keychain / Keystore / libsecret）
- 匯入 `.apkg` 時會驗證檔案格式，防範惡意的 zip 或 SQL 內容
