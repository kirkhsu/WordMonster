# WordMonster

WordMonster 是一款英文單字學習 App，用 **FSRS 間隔重複**排程複習，再加上**怪獸戰鬥**小遊戲提高學習動機。目標使用者是母語為中文、想背英文單字的學生與上班族。

- 平台：Flutter（iOS / Android，開發與整合測試也可在 Linux 桌面執行）
- 資料：離線優先，存在本機 SQLite，並用 SQLite3MultipleCiphers 加密；沒有帳號，也沒有雲端同步

## 功能

| 模組 | 說明 |
|---|---|
| 卡組管理 | 建立、編輯、刪除卡組與單字卡（單字、詞性、中文釋義、例句、音標） |
| Anki 匯入 | 匯入 `.apkg` 卡組（含音訊），重複匯入時依策略略過或覆蓋，失敗的筆數會列在報告中 |
| 學習 / 複習 | 翻卡後自評 Again / Hard / Good / Easy，依 FSRS 計算下次複習時間 |
| 每日複習 | 今日到期的卡片加上每日新卡上限；另有弱點練習（錯題本） |
| 怪獸戰鬥 | 四選一選擇題，答對攻擊怪獸、答錯扣血；作答結果會回寫 SRS 排程 |
| 遊戲化 | 經驗值、等級、怪獸收集 |
| 進度統計 | 每日學習數、連續天數（Streak）、熟練度分佈、未來到期預測 |
| 其他 | TTS 發音、每日複習提醒（本機推播）、學習資料匯出與還原 |

完整需求請見 [`docs/01-srs.md`](docs/01-srs.md)。

## 架構

採 Clean Architecture，展示層使用 BLoC，依賴方向由外向內，Domain 層不依賴任何框架。

```
lib/
├── domain/          # Pure business logic: card, deck, review, srs, scheduling,
│                    # progress, learner, monster, battle, import, shared
├── application/     # Use cases and ports (interfaces implemented by infrastructure)
├── infrastructure/  # drift/sqlite persistence, FSRS adapter, Anki importer (ACL),
│                    # TTS/audio, notifications, backup, secure storage, word bank
├── presentation/    # Screens and BLoCs: today, study, deck, import, battle,
│                    # collection, monster, progress, backup, settings
├── app/             # App root and dependency injection (get_it)
└── l10n/            # ARB files and generated localizations
assets/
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
- Linux 桌面執行需要 `libsecret`（用來保存資料庫金鑰），例如在 Ubuntu 上：

	```bash
	sudo apt install libsecret-1-dev
	```

## 快速開始

```bash
flutter pub get

# Regenerate drift code after changing tables (app_database.g.dart)
dart run build_runner build --delete-conflicting-outputs

# Regenerate localizations after editing lib/l10n/app_zh.arb
flutter gen-l10n

flutter run
```

## 測試

```bash
# Unit and widget tests
flutter test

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
