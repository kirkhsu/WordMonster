# WordMonster — 階段三：物件導向設計（OOD）

> 狀態：✅ 已確認（2026-12-01）；階段四實作期間的變更見第 0.1 節
> 前置文件：[01-srs.md](01-srs.md)、[02-ooa.md](02-ooa.md)

## 0. 本階段決議

| # | 問題 | 決議 |
|---|---|---|
| Q-G | `.apkg` 格式版本 | 新格式（`anki21b`，zstd 壓縮）與舊格式（`anki2` / `anki21`）都支援；若 zstd 套件在 iOS / Android 有問題，退回只支援舊格式，並在畫面上教使用者勾選「支援舊版 Anki」 |
| Q-H | 欄位對應 | 自動偵測 + 預覽畫面手動調整（`previewApkg`） |
| Q-I | 遊戲與經驗值數值 | 先用 `BattleRules`、`ExpPolicy`、`PlayerLevel` 預設值，之後再調整 |
| Q-J | 技術棧 | `flutter_bloc` + `get_it` + `drift`（加密改為 SQLite3MultipleCiphers，見 0.1 節） |
| Q-K | 新增事件 | 新增 `DailyQueueCompleted` |

### 0.1 階段四實作期間的設計變更（C-1～C-57 已確認）

| # | 變更 | 原因 |
|---|---|---|
| C-1 | 資料庫加密由 `sqlcipher_flutter_libs`（SQLCipher）改為 `package:sqlite3` build hook 內建的 **SQLite3MultipleCiphers**（`hooks.user_defines.sqlite3.source: sqlite3mc`） | `sqlcipher_flutter_libs` 已停止維護（`0.7.0+eol`）；sqlite3mc 版本較新、不依賴 OpenSSL、MIT 授權 |
| C-2 | `Card`、`ReviewContext`、`SchedulingResult`、`SchedulingAlgorithm.next` 新增 **`learningStep`**（`int?`，Learning / Relearning 時必填，其餘為 null） | FSRS 依學習步驟（1 分鐘、10 分鐘…）推進；缺少此欄位，新卡會停在 Learning |
| C-3 | `SchedulingAlgorithm` 合約改為「**除 Review 間隔的 fuzz 外**，結果固定」；`FsrsAlgorithm` 正式環境啟用 fuzz，測試關閉 | 分散未來每日複習量 |
| C-4 | `StudySettings.reminderTime` 型別由 Flutter `TimeOfDay` 改為 Domain 值物件 **`ReminderTime`** | Domain 層不能依賴 Flutter |
| C-5 | `StudyService.completeDailyQueue()` 回傳 `Future<bool>`（是否發出事件）；仍有到期卡時為 no-op | 單卡組佇列完成時，其他卡組可能仍有到期卡 |
| C-6 | `StudyService` 併入實作第 2 步 | 原實作順序遺漏此服務 |
| C-7 | `CardRepository` 新增 `findHeadwordIndex(deckId)`；`WordContent` 新增 `headwordKey`、`withAudioRef()` | 匯入時一次載入重複判斷索引，避免每筆查詢（NFR-02）；重複判斷規則（大小寫不敏感）屬於 Domain |
| C-8 | `FieldMapping` 新增 `noteTypeName`；其他 Note 類型的筆數記為失敗 | 欄位對應只對單一 Note 類型有意義（真實卡組 7000 就含兩種類型）；符合 BR-10 |
| C-9 | `AnkiPackage` 改為「已開啟的套件」：`extractMedia(fileName)` 逐檔解壓 + `dispose()`，取代 `AnkiMediaFile` 清單 | 真實卡組達 136 MB／7,500 個媒體檔，不能先全部解壓 |
| C-10 | `MediaStore.saveAudio` 加入 `cardId`，儲存檔名由 id 產生（`media/<deckId>/<cardId>.<ext>`）；新增 `deleteAudio`、`resolvePath`、`AudioFormats` | 檔名不採用套件內容，防止惡意套件決定寫入位置；回復時清除音檔 |
| C-11 | `ImportPreview` 新增 `noteTypes`；`ImportApkgCommand` 未指定目標時以套件卡組名建立新卡組 | 預覽需讓使用者選 Note 類型；簡化常見流程 |
| C-12 | ⚠️ **第一版不支援 `collection.anki21b`**，遇到時提示使用者以「支援舊版 Anki」重新匯出（Q-G 原決議為兩種都支援） | 手上 3 個真實卡組都是舊格式，沒有新格式樣本可驗證；新格式另需 zstd + protobuf，待取得樣本後再實作 |
| C-13 | 新增 `IdGenerator` port、`InvalidDeckNameException`；`ImportStatus` 不含 Pending；`ImportReport.total` 改為計算值 | Domain 不依賴 uuid 套件；卡組名稱為使用者輸入；`start()` 即進入 Running；不變條件由結構保證 |
| C-14 | 資料庫新增 `decks` 表，`cards.deck_id` 外鍵 `ON DELETE CASCADE` | 刪除卡組時由資料庫保證連帶刪除（Q-F） |
| C-15 | `BattleService` 改依賴新 port **`PlayerLevelReader`**（取代 `LearnerProgressRepository`），第 5 步以 LearnerProgress 實作 | 戰鬥只需讀取等級；也讓第 4 步不必依賴第 5 步 |
| C-16 | `PlayerLevel`、`ExpPolicy` 提前於第 4 步實作；`OwnedMonster.level` 由 exp 以同一條曲線推導，不另存 `_level` | 怪獸升級需要等級曲線；推導值不會與 exp 不一致 |
| C-17 | 敵方 HP = `min(baseHp, 題數)` | 卡組學過的卡少於 10 張時，全對仍能獲勝；`Escaped` 的意義變為「題目用完但未擊倒」 |
| C-18 | `EnemySelector` 規則：稀有怪 Lv3、史詩怪 Lv6 解鎖；權重 普通 70／稀有 25／史詩 5 | OOD 未定義具體規則 |
| C-19 | `BattleSessionFactory.create` 加入 `id`、`now` 參數；到期卡優先且各組內隨機；選項取釋義第一行（上限 80 字）；新卡可作干擾選項；湊不到 3 個不同干擾選項的卡會被略過 | 真實卡組釋義常為多行長文字；避免重複選項 |
| C-20 | `BattleService` 增加 `DeckRepository`、`IdGenerator` 依賴與 `findSession()`；`answer()` 的作答紀錄、戰鬥狀態與 `BattleFinished` 處理在同一交易，失敗時捨棄該場戰鬥 | NFR-03；避免記憶體中的戰鬥與資料庫不一致 |
| C-21 | `MonsterSpecies.attack` 目前僅供圖鑑顯示，傷害仍由 `BattleRules.damagePerWrong` 決定 | 保留給之後平衡調整 |
| C-22 | 新增 `CollectionService.bestiary()`（圖鑑讀取） | 收藏畫面需要「全部種類 + 是否已收集」 |
| C-23 | 資料庫新增 `owned_monsters` 表；圖鑑資料 `assets/monsters/species.json`（9 隻原創怪獸，精靈圖待設計） | — |
| C-24 | `ProgressQueryService` 直接實作 `PlayerLevelReader` | 等級本來就是進度查詢的一部分，不需要另一個 adapter |
| C-25 | `LearnerProgress` 只持有「一個學習日」的 `activity`（取代 `_today`），由 Repository 依事件的 `studyDay` 載入；`recordDailyQueueCompleted` 回傳是否發獎勵；Streak 忽略較早日期的延遲事件，且「最後學習日為今天或昨天」都算連續中 | 學習跨越凌晨 4:00 時，事件仍記在正確的學習日；今天尚未學習時不應顯示中斷 |
| C-26 | `StatsQuery` 與讀取模型（`MasteryDistribution` 含 `completion`、`DueForecastEntry`）放在 Application ports；到期預測依 `StudyDay` 分桶、逾期卡併入今天；活動歷史補零、單次查詢上限 366 天 | 圖表需要連續資料；4:00 換日規則只在 `StudyDay` 一處實作 |
| C-27 | 資料庫新增 `learner_progress`、`daily_activities`（以 `YYYY-MM-DD` 為鍵）；`StudyDay` 新增 `fromDate`、`parseIsoDate`、`toIsoDate` | — |
| C-28 | UI 元件改用 pub 套件 **`material_ui`**；SDK 下限提高到 3.10 | Flutter 3.47 起 `package:flutter/material.dart` 已 deprecated |
| C-29 | 單純載入／指令型畫面用 **Cubit**（Today、DeckList、Import），事件流程較多的學習畫面用 **Bloc**（`StudyBloc`） | Cubit 是 Bloc 的簡化形式，同屬 `flutter_bloc`，減少樣板碼 |
| C-30 | `StudyService` 新增 `getTodayOverview()` → `TodayOverview(dueCount, newAvailable)` | 首頁需要今日工作量 |
| C-31 | 錯誤訊息依例外**類型**對應到在地化文字；例外本身的英文訊息只供 log，永不顯示 | 避免顯示技術訊息或內部細節 |
| C-32 | 新增 Presentation 層 port `ApkgFilePicker`（`file_selector` 實作），由 Composition Root 註冊 | 測試可替換系統檔案對話框 |
| C-33 | Composition Root：`configureDependencies(executor, appDataPath, tempPath, …)`，測試以記憶體資料庫與假演算法呼叫同一份組裝程式 | 測試與正式環境走同一條組裝路徑 |
| C-34 | 6a 的首頁只有「今日」「卡組」兩個分頁，6b 再加入戰鬥、圖鑑、進度 | 分批交付（已確認） |
| C-35 | `ImportError` 新增 `kind`（`ImportFailureKind`：筆記類型不符／欄位不足／內容無效）；`ImportJob.recordFailed` 與 `NoteMappingResult.failure` 帶入類別；UI 依類別彙總顯示中文 | Linux 實機截圖發現匯入報告顯示英文技術原因（違反 C-31） |
| C-36 | `FileMediaStore` 內部改用同步檔案 I/O；`ImportDeckService` 每處理 100 筆讓出一次事件迴圈 | Linux 實機量測：桌面嵌入層每次非同步檔案操作都要經過平台主迴圈，GRE 匯入 38 秒；改後 3.4 秒 |
| C-37 | 首頁分頁增加為五個：今日、卡組、戰鬥、圖鑑、進度；戰鬥大廳依各卡組「已學過卡片數」（熟練度分佈 total − new）顯示是否可出戰 | 6b 交付；BR-12 在進入戰鬥前就讓使用者看見 |
| C-38 | 「是否為新收服」由 `BattleCubit` 在開戰前讀取圖鑑比對得出（`BattleService.answer` 不回傳 `CollectResult`） | 收藏由事件處理器負責，避免 Battle 依賴 Collection |
| C-39 | 怪獸圖改為程式繪製的佔位圖 `MonsterAvatar`：外型由 species id（FNV-1a 雜湊）決定、顏色依稀有度、史詩怪有角、未收服顯示剪影 | 已確認；正式美術完成後只需替換此元件 |
| C-40 | 圖表以一般 Widget 實作（不引入圖表套件）：單一數列長條圖與熟練度分段長條；顏色採 dataviz 驗證過的藍色系（`ChartColors`，淺／深色各自驗證），附數據表 | 需求只有兩種簡單圖表；可及性（非僅顏色、提供表格、深色模式） |
| C-41 | （階段五 R1）共用值物件 `CardState`、`MemoryState`、`Rating`、`ReviewSource` 移至新模組 `domain/srs/`；`PlayerLevel` 移至 `domain/shared/` | 消除 5 條 Domain 模組循環依賴（審查 §3） |
| C-42 | （階段五 R2）所有資料庫語句經 `PersistenceErrorInterceptor`：SQLITE_FULL → `StorageFullException`，其他 → `PersistenceException`；訊息只含錯誤碼與操作類型 | 落實 OOD 4.2 合約；磁碟滿可被辨識 |
| C-43 | （階段五 R3）新增 `package:logging`；UI 錯誤邊界以 `reportError` 記錄英文 log，非本系統例外只記錄型別 | 可診斷性；避免 log 洩漏路徑或學習內容 |
| C-44 | （階段五 R4）移除 `CardRepository.existsHeadword`、`findByIds`，`DeckRepository.findBuiltInByName`，`ImportJob.fail`／`ImportStatus.failed`，`MasteryDistribution.countOf` | 無呼叫者（YAGNI）；內建單字庫實作時再加入所需查詢 |
| C-45 | （階段五 R8）文件命名對齊實作：OOD 1.1 的 `SecureKeyProvider` 即 `DatabaseKeyProvider`（金鑰產生與讀取）+ `SecretStore` port（`FlutterSecureSecretStore` 實作）；分層圖補上 Presentation → Domain 的唯讀依賴 | 審查 G-1、G-3 |
| C-46 | （7a）`CardRepository` 新增 `findByDeck(deckId, query, offset, limit)`、`delete(cardId)`；`DeckService` 新增 `listCards`、`deleteCard`（BR-11：內建卡組不可刪改） | FR-01 卡片瀏覽、編輯、刪除；搜尋以 `substr` 前綴比對，使用者輸入不需跳脫 |
| C-47 | （7a）`StudySettings` 新增 `reminderEnabled`（預設 false）與 `copyWith`；資料庫 schema **v1 → v2**（`learners.reminder_enabled`，含 migration） | FR-13 需要開關；開啟提醒需使用者授權通知 |
| C-48 | （7a）新增 port `PronunciationPlayer`（`AudioFirstPronunciationPlayer`：匯入音檔優先、TTS 備援；`audioplayers` + `flutter_tts`） | FR-12，已確認 |
| C-49 | （7a）新增 port `ReminderScheduler`（`flutter_local_notifications` 非精確每日排程；Linux 不支援定時通知時 `isSupported = false`）與 `LearnerService`；無法啟用提醒時設定一律存為關閉 | FR-13；儲存的設定永遠與平台實際狀態一致 |
| C-50 | （7a）匯入預覽可選「匯入到」既有可編輯卡組（`ImportCubit` 依賴 `DeckService`） | FR-02 |
| C-51 | （7a）戰鬥畫面不提供發音按鈕 | 「看中文選英文」題型中播放發音等於公布答案 |
| C-52 | （7b）新增 port `WordBankSource`（`AssetWordBankSource`：`assets/word_bank/index.json` + 各卡組 JSON，**必須記錄 license 與 source**）與 `BuiltInDeckProvisioner`；卡組 id 固定為 `builtin-<key>`，以 headword 比對升級、保留學習進度、不刪除已移除的字；App 啟動時執行，失敗只記錄 log | FR-15 機制；字表決議 (c) 暫不提供，`index.json` 為空 |
| C-53 | （7b）新增 port `BackupStore`（`ZipBackupStore`）與 `BackupService`；格式 `.wmbackup`＝zip（`manifest.json`、`data.json`、`media/…`）；還原時每筆資料經 Domain 建構子驗證、單一交易取代全部資料、交易提交後才替換音檔資料夾；還原後在本機重新套用提醒設定 | FR-14（含還原，已確認） |
| C-54 | （7b）`ReviewLogRepository.appendAll`；新增 `InvalidBackupException`、`UnsupportedBackupVersionException`；`FileMediaStore.invalidateDirectoryCache` | 還原效能；錯誤可辨識；還原後資料夾快取失效 |
| C-55 | （7b）Presentation port `BackupFileGateway`：桌面用存檔對話框，Android／iOS 寫入暫存後以分享面板交出（`share_plus`），因 `file_selector` 在行動平台沒有存檔對話框 | 平台差異 |
| C-56 | （7c）統計圖表加入「週／月」切換（`ChartRange`：週 = 7 天、月 = 30 天，每天一根長條）；到期預測與作答歷史同步切換，預設為週（原固定 14 天）；切換時只重新查詢圖表，較慢的舊請求結果會被丟棄；x 軸標籤改為首尾貼齊圖表邊緣 | FR-10；30 根長條在手機上每欄約 10px，標籤放在欄內會超出圖表 |
| C-57 | （7c）`PronunciationPlayer` 新增 `speakExample(content)`：只用 TTS（匯入音檔只有單字錄音）；朗讀前由 `SpeakableText.example` 取出英文部分（遇到中日韓文字就切段，保留至少 3 個英文單字、且不含 `=` 的片段，上限 300 字）；沒有可朗讀的英文時不顯示按鈕；例句屬於答案，翻面後才出現 | FR-12；真實卡組的例句欄常混有中文翻譯與筆記，直接交給英文語音會亂念 |

## 1. 模組分層設計

### 1.1 分層與依賴方向

```mermaid
flowchart TB
	subgraph P["Presentation 層 - Flutter Widgets + BLoC"]
		P1["Pages / Widgets"]
		P2["DeckBloc / ImportBloc / StudyBloc / BattleBloc / ProgressBloc / CollectionBloc"]
	end
	subgraph A["Application 層 - Use Case Services"]
		A1["StudyService / ReviewRecorder"]
		A2["BattleService"]
		A3["ImportDeckService / DeckService / BuiltInDeckProvisioner"]
		A4["ProgressQueryService"]
		A5["Event Handlers"]
		A6["Ports - AnkiPackageReader / MediaStore / WordBankSource / StatsQuery / TextToSpeech / ReminderScheduler"]
	end
	subgraph D["Domain 層 - 純 Dart，不依賴任何套件"]
		D1["Aggregates - Card / BattleSession / LearnerProgress / MonsterCollection / ImportJob / Deck / Learner"]
		D2["Domain Services - Scheduler / BattleSessionFactory / EnemySelector"]
		D3["Repository Interfaces / SchedulingAlgorithm / UnitOfWork / DomainEventBus / Clock"]
		D4["Value Objects / Domain Events / Exceptions"]
	end
	subgraph I["Infrastructure 層"]
		I1["Drift + SQLite3MultipleCiphers Repositories / DriftUnitOfWork"]
		I2["ApkgArchiveReader - 防腐層"]
		I3["FsrsAlgorithm - 包裝 fsrs 套件"]
		I4["FlutterTtsAdapter / LocalNotificationAdapter / FileMediaStore"]
		I5["AssetWordBankSource / AssetMonsterSpeciesRepository / DatabaseKeyProvider + SecretStore"]
	end
	C["Composition Root - get_it 依賴注入"]

	P --> A
	P -.->|"唯讀：顯示 Domain 實體與值物件"| D
	A --> D
	I -.->|"實作介面"| D
	I -.->|"實作 Ports"| A
	C --> P
	C --> A
	C --> I
```

**依賴規則**
- 依賴方向一律由外向內。Domain 層不 import Flutter，也不 import `drift`、`fsrs` 等任何第三方套件。
- 需要存取外部資源（檔案、TTS、推播）的介面稱為 Port，定義在 Application 層，由 Infrastructure 層實作。
- 只有 Composition Root 同時認識所有層，負責組裝依賴。

### 1.2 Flutter 專案目錄結構

```
lib/
	main.dart
	app/
		di/service_locator.dart          # composition root (get_it)
		router.dart
	presentation/
		deck/ import/ study/ battle/ progress/ collection/
	application/
		study/ battle/ import/ deck/ progress/ collection/
		events/                          # event handlers
		ports/                           # AnkiPackageReader, MediaStore, StatsQuery ...
	domain/
		shared/                          # AggregateRoot, DomainEvent, Clock, StudyDay, exceptions
		learner/ deck/ card/ review/ scheduling/
		import/ battle/ monster/ progress/
	infrastructure/
		persistence/                     # drift database, tables, repositories, unit of work
		anki/                            # apkg reader (anti-corruption layer)
		scheduling/                      # FsrsAlgorithm
		media/ tts/ notification/ security/ assets/
assets/
	word_bank/                           # built-in decks (open-licensed, versioned JSON)
	monsters/species.json
test/                                    # mirrors lib/ structure
```

### 1.3 技術選型

| 用途 | 套件 | 理由 |
|---|---|---|
| 狀態管理 | `flutter_bloc` | 符合組織規範的 MVVM / BLoC，也容易測試 |
| 依賴注入 | `get_it` | 輕量，Composition Root 寫法清楚 |
| 資料庫 | `drift` + `sqlite3`（hook：`sqlite3mc`） | 型別安全的 SQL、支援交易，並以 SQLite3MultipleCiphers 加密（NFR-04，C-1） |
| 加密金鑰保存 | `flutter_secure_storage` | 金鑰存在 Keychain / Keystore |
| FSRS 演算法 | `fsrs`（open-spaced-repetition 官方 Dart 版） | 只透過 Adapter 使用，Domain 不直接依賴 |
| 讀取 `.apkg` | `archive` + `sqlite3`（新格式另需 zstd 解壓套件） | 解壓縮後讀取 Anki 的 collection 資料庫 |
| 發音 | `flutter_tts` | 呼叫系統 TTS |
| 提醒 | `flutter_local_notifications` | 本機推播 |

## 2. 詳細類別圖

標示方式：`+` 為 public，`-` 為 private，`#` 為 protected，`$` 為 static。

### 2.1 卡片與 SRS 排程核心（Domain）

```mermaid
classDiagram
	direction TB

	class AggregateRoot {
		<<abstract>>
		-List~DomainEvent~ _events
		#addEvent(DomainEvent event) void
		+pullDomainEvents() List~DomainEvent~
	}

	class Card {
		-CardId _id
		-DeckId _deckId
		-WordContent _content
		-CardState _state
		-MemoryState? _memory
		-DateTime? _dueAt
		-int? _learningStep
		-int _scheduledDays
		-int _reps
		-int _lapses
		+createNew(CardId id, DeckId deckId, WordContent content) Card$
		+applyReview(Rating rating, ReviewSource source, DateTime now, Scheduler scheduler) ReviewLog
		+isDue(StudyDay day) bool
		+isLearned() bool
		+masteryLevel() MasteryLevel
		+editContent(WordContent content) void
		-toReviewContext(DateTime now) ReviewContext
	}

	class WordContent {
		<<ValueObject>>
		+String headword
		+String meaningZh
		+String? partOfSpeech
		+String? phonetic
		+String? exampleSentence
		+AudioRef? audioRef
	}

	class MemoryState {
		<<ValueObject>>
		+double stability
		+double difficulty
		+DateTime lastReviewedAt
	}

	class ReviewLog {
		-LogId _id
		-CardId _cardId
		-Rating _rating
		-ReviewSource _source
		-DateTime _reviewedAt
		-CardState _stateBefore
		-int _scheduledDays
		-bool _affectsSchedule
		+isCorrect() bool
	}

	class Scheduler {
		<<DomainService>>
		-SchedulingAlgorithm _algorithm
		-double _desiredRetention
		+Scheduler(SchedulingAlgorithm algorithm, double desiredRetention)
		+decide(ReviewContext context, Rating rating, ReviewSource source, DateTime now) SchedulingDecision
	}

	class SchedulingAlgorithm {
		<<interface>>
		+next(MemoryState? memory, CardState state, int? learningStep, Rating rating, DateTime now, double desiredRetention) SchedulingResult
		+retrievability(MemoryState memory, DateTime now) double
	}

	class FsrsAlgorithm {
		<<Infrastructure>>
		-bool _enableFuzzing
		+next(MemoryState? memory, CardState state, int? learningStep, Rating rating, DateTime now, double desiredRetention) SchedulingResult
		+retrievability(MemoryState memory, DateTime now) double
	}

	class ReviewPolicy {
		<<interface>>
		+shouldReschedule(ReviewContext context, Rating rating) bool
		+forSource(ReviewSource source) ReviewPolicy$
	}
	class StandardReviewPolicy {
		+shouldReschedule(ReviewContext context, Rating rating) bool
	}
	class PracticeReviewPolicy {
		+shouldReschedule(ReviewContext context, Rating rating) bool
	}

	class ReviewContext {
		<<ValueObject>>
		+CardState state
		+MemoryState? memory
		+bool isDueToday
		+int? learningStep
	}
	class SchedulingResult {
		<<ValueObject>>
		+MemoryState memory
		+CardState state
		+DateTime dueAt
		+int scheduledDays
		+int? learningStep
	}
	class SchedulingDecision {
		<<ValueObject>>
		+bool affectsSchedule
		+SchedulingResult? result
	}

	class StudyDay {
		<<ValueObject>>
		+int dayStartHour = 4$
		+DateTime date
		+DateTime startsAt
		+DateTime endsAt
		+of(DateTime localNow) StudyDay$
		+previous() StudyDay
	}

	class ReviewQueue {
		-QueueType _type
		-StudyDay _day
		-List~CardId~ _cardIds
		-int _cursor
		+nextCardId() CardId?
		+onReviewed(CardId id, DateTime? newDueAt) void
		+remaining() int
		+isCompleted() bool
	}

	class WeakWordList {
		<<ValueObject>>
		+int minLogs = 3$
		+List~CardId~ cardIds
		+analyze(List~CardLogHistory~ histories, int windowSize, double threshold) WeakWordList$
	}

	class Rating {
		<<enumeration>>
		Again
		Hard
		Good
		Easy
	}
	class CardState {
		<<enumeration>>
		New
		Learning
		Review
		Relearning
	}
	class ReviewSource {
		<<enumeration>>
		Study
		WeakPractice
		Battle
	}
	class QueueType {
		<<enumeration>>
		Daily
		Weak
	}
	class MasteryLevel {
		<<enumeration>>
		New
		Learning
		Young
		Mature
	}

	AggregateRoot <|-- Card
	Card *-- WordContent
	Card *-- MemoryState
	Card ..> ReviewLog : creates
	Card ..> Scheduler : uses
	Card ..> ReviewContext : creates
	Scheduler --> SchedulingAlgorithm
	Scheduler ..> ReviewPolicy : resolves by source
	Scheduler ..> SchedulingDecision : returns
	SchedulingAlgorithm <|.. FsrsAlgorithm
	ReviewPolicy <|.. StandardReviewPolicy
	ReviewPolicy <|.. PracticeReviewPolicy
	SchedulingDecision *-- SchedulingResult
	ReviewQueue --> StudyDay
	ReviewQueue --> QueueType
	ReviewLog --> Rating
	ReviewLog --> ReviewSource
	Card --> CardState
	Card ..> MasteryLevel
```

- **BR-01**：`Card` 沒有 `dueAt` 或 `memory` 的 setter，唯一能改變排程的入口是 `applyReview()`，而且只能透過 `Scheduler` 計算。
- **BR-04**：`ReviewPolicy.forSource()` 對 Study 來源回傳 `StandardReviewPolicy`，對 WeakPractice 和 Battle 回傳 `PracticeReviewPolicy`。
- `Scheduler` 和 `Card` 之間不會循環依賴：`Card` 只把 `ReviewContext` 這個值物件交給 `Scheduler`。

### 2.2 學習與複習（Application + Repository）

```mermaid
classDiagram
	direction LR

	class StudyBloc {
		<<Presentation>>
		-StudyService _service
		-ReviewQueue? _queue
		+add(StudyEvent event) void
	}

	class StudyService {
		-CardRepository _cards
		-ReviewLogRepository _logs
		-LearnerRepository _learner
		-ReviewRecorder _recorder
		-DomainEventBus _bus
		-Clock _clock
		+buildDailyQueue(DeckId? deckId) Future~ReviewQueue~
		+buildWeakQueue(DeckId? deckId) Future~ReviewQueue~
		+getCard(CardId id) Future~Card~
		+submitReview(CardId id, Rating rating, QueueType type) Future~ReviewResult~
		+completeDailyQueue() Future~bool~
	}

	class ReviewRecorder {
		-CardRepository _cards
		-ReviewLogRepository _logs
		-LearnerRepository _learner
		-SchedulingAlgorithm _algorithm
		-UnitOfWork _uow
		-DomainEventBus _bus
		-Clock _clock
		+record(CardId id, Rating rating, ReviewSource source) Future~ReviewResult~
	}

	class ReviewResult {
		<<ValueObject>>
		+CardId cardId
		+bool affectsSchedule
		+DateTime? nextDueAt
	}

	class Learner {
		-LearnerId _id
		-String _displayName
		-StudySettings _settings
		+settings() StudySettings
		+updateSettings(StudySettings settings) void
	}
	class StudySettings {
		<<ValueObject>>
		+int dailyNewLimit
		+double desiredRetention
		+ReminderTime reminderTime
		+int weakWindowSize
		+double weakThreshold
	}

	class CardRepository {
		<<interface>>
		+findById(CardId id) Future~Card?~
		+findDue(DeckId? deckId, DateTime before, int limit) Future~List~Card~~
		+findNew(DeckId? deckId, int limit) Future~List~Card~~
		+findLearned(DeckId deckId, int limit) Future~List~Card~~
		+countNewIntroducedOn(StudyDay day) Future~int~
		+countDue(DeckId? deckId, DateTime before) Future~int~
		+findHeadwordIndex(DeckId deckId) Future~Map~
		+save(Card card) Future~void~
		+saveAll(List~Card~ cards) Future~void~
	}
	class ReviewLogRepository {
		<<interface>>
		+append(ReviewLog log) Future~void~
		+findRecentHistories(DeckId? deckId, int windowSize) Future~List~CardLogHistory~~
	}
	class LearnerRepository {
		<<interface>>
		+load() Future~Learner~
		+save(Learner learner) Future~void~
	}
	class UnitOfWork {
		<<interface>>
		+run(TransactionBlock action) Future~T~
	}
	class DomainEventBus {
		<<interface>>
		+subscribe(EventHandler handler) void
		+publishAll(List~DomainEvent~ events) Future~void~
	}
	class Clock {
		<<interface>>
		+now() DateTime
	}

	class DriftCardRepository {
		<<Infrastructure>>
	}
	class DriftReviewLogRepository {
		<<Infrastructure>>
	}
	class DriftUnitOfWork {
		<<Infrastructure>>
	}
	class InProcessEventBus {
		<<Infrastructure>>
	}
	class SystemClock {
		<<Infrastructure>>
	}

	StudyBloc --> StudyService
	StudyService --> ReviewRecorder
	StudyService --> CardRepository
	StudyService --> ReviewLogRepository
	StudyService --> LearnerRepository
	StudyService --> DomainEventBus
	ReviewRecorder --> CardRepository
	ReviewRecorder --> ReviewLogRepository
	ReviewRecorder --> UnitOfWork
	ReviewRecorder --> DomainEventBus
	ReviewRecorder ..> ReviewResult
	Learner *-- StudySettings
	LearnerRepository ..> Learner
	CardRepository <|.. DriftCardRepository
	ReviewLogRepository <|.. DriftReviewLogRepository
	UnitOfWork <|.. DriftUnitOfWork
	DomainEventBus <|.. InProcessEventBus
	Clock <|.. SystemClock
```

- `ReviewRecorder` 是共用的作答紀錄服務，`StudyService` 和 `BattleService` 都透過它寫入作答，三種來源走同一條路徑。
- `ReviewQueue` 存在 `StudyBloc` 的狀態裡，屬於 UI 層的工作階段，不寫入資料庫。

### 2.3 匯入與卡組（含 Anki 防腐層）

```mermaid
classDiagram
	direction LR

	class ImportBloc {
		<<Presentation>>
	}
	class ImportDeckService {
		-AnkiPackageReader _reader
		-AnkiNoteMapper _mapper
		-DeckRepository _decks
		-CardRepository _cards
		-MediaStore _media
		-UnitOfWork _uow
		-DomainEventBus _bus
		-Clock _clock
		+previewApkg(String filePath) Future~ImportPreview~
		+importApkg(ImportApkgCommand command) Future~ImportReport~
	}
	class ImportApkgCommand {
		<<ValueObject>>
		+String filePath
		+DeckId? targetDeckId
		+String? newDeckName
		+FieldMapping mapping
		+DuplicatePolicy duplicatePolicy
	}
	class ImportPreview {
		<<ValueObject>>
		+String deckName
		+int noteCount
		+List~String~ fieldNames
		+List~AnkiNote~ samples
		+FieldMapping suggestedMapping
	}

	class AnkiPackageReader {
		<<interface>>
		+read(String filePath) Future~AnkiPackage~
	}
	class AnkiPackage {
		<<DTO>>
		+String deckName
		+List~AnkiNote~ notes
		+List~AnkiMediaFile~ mediaFiles
	}
	class AnkiNote {
		<<DTO>>
		+int noteId
		+String noteTypeName
		+List~String~ fieldNames
		+List~String~ fieldValues
	}
	class AnkiMediaFile {
		<<DTO>>
		+String fileName
		+String tempPath
	}
	class AnkiNoteMapper {
		+map(AnkiNote note, FieldMapping mapping) NoteMappingResult
		-sanitizeHtml(String raw) String
		-extractSoundRef(String raw) String?
	}
	class FieldMapping {
		<<ValueObject>>
		+int headwordIndex
		+int meaningIndex
		+int? partOfSpeechIndex
		+int? phoneticIndex
		+int? exampleIndex
		+int? audioIndex
		+suggestFrom(List~String~ fieldNames) FieldMapping$
	}
	class NoteMappingResult {
		<<ValueObject>>
		+bool isSuccess
		+WordContent? content
		+String? audioFileName
		+String? failureReason
	}

	class ImportJob {
		-ImportJobId _id
		-String _fileName
		-DeckId _targetDeckId
		-DuplicatePolicy _policy
		-ImportStatus _status
		-ImportReport _report
		+start(ImportJobId id, String fileName, DeckId deckId, DuplicatePolicy policy) ImportJob$
		+recordImported() void
		+recordSkipped() void
		+recordFailed(int noteId, String reason) void
		+complete(DateTime now) ImportReport
	}
	class ImportReport {
		<<ValueObject>>
		+int total
		+int imported
		+int skipped
		+int failed
		+List~ImportError~ errors
	}

	class Deck {
		-DeckId _id
		-String _name
		-DeckSource _source
		-String? _builtInVersion
		+createUserDeck(DeckId id, String name) Deck$
		+createImported(DeckId id, String name) Deck$
		+createBuiltIn(DeckId id, String name, String version) Deck$
		+isContentEditable() bool
		+rename(String name) void
	}
	class DeckService {
		-DeckRepository _decks
		-CardRepository _cards
		-MediaStore _media
		-UnitOfWork _uow
		+createDeck(String name) Future~Deck~
		+addCard(DeckId deckId, WordContent content) Future~Card~
		+editCard(CardId cardId, WordContent content) Future~void~
		+deleteDeck(DeckId deckId) Future~void~
	}
	class BuiltInDeckProvisioner {
		-WordBankSource _source
		-DeckRepository _decks
		-CardRepository _cards
		-UnitOfWork _uow
		+ensureProvisioned() Future~void~
	}

	class DeckRepository {
		<<interface>>
		+findById(DeckId id) Future~Deck?~
		+findAll() Future~List~Deck~~
		+save(Deck deck) Future~void~
		+deleteCascade(DeckId id) Future~void~
	}
	class MediaStore {
		<<interface>>
		+saveAudio(DeckId deckId, String sourcePath, String fileName) Future~AudioRef~
		+deleteByDeck(DeckId deckId) Future~void~
	}
	class WordBankSource {
		<<interface>>
		+loadCatalog() Future~WordBankCatalog~
	}

	class ApkgArchiveReader {
		<<Infrastructure>>
		-int _maxUncompressedBytes
		-validateEntryPath(String path) void
		-openCollection(String dbPath) Database
	}
	class FileMediaStore {
		<<Infrastructure>>
	}
	class AssetWordBankSource {
		<<Infrastructure>>
	}

	ImportBloc --> ImportDeckService
	ImportDeckService ..> ImportApkgCommand
	ImportDeckService ..> ImportPreview
	ImportDeckService --> AnkiPackageReader
	ImportDeckService --> AnkiNoteMapper
	ImportDeckService --> DeckRepository
	ImportDeckService --> MediaStore
	ImportDeckService ..> ImportJob : orchestrates
	ImportJob *-- ImportReport
	AnkiPackage *-- AnkiNote
	AnkiPackage *-- AnkiMediaFile
	AnkiNoteMapper ..> FieldMapping
	AnkiNoteMapper ..> NoteMappingResult
	AnkiPackageReader <|.. ApkgArchiveReader
	MediaStore <|.. FileMediaStore
	WordBankSource <|.. AssetWordBankSource
	DeckService --> DeckRepository
	DeckService --> MediaStore
	BuiltInDeckProvisioner --> WordBankSource
	BuiltInDeckProvisioner --> DeckRepository
	DeckRepository ..> Deck
```

**防腐層邊界**：`AnkiPackage` 和 `AnkiNote` 是 Application 層的 DTO，Anki 的 Note、Model、Field、HTML 等概念只存在於 `ApkgArchiveReader` 和 `AnkiNoteMapper` 裡，進入 Domain 的只有乾淨的 `WordContent`。

**安全措施（NFR-04、NFR-09）**
- 防 Zip Slip：拒絕含 `..` 或絕對路徑的壓縮檔項目。
- 防 Zip Bomb：設定解壓縮後的大小上限。
- 開啟 collection 資料庫時用唯讀模式，查詢一律使用參數化查詢。
- `AnkiNoteMapper` 清除欄位中的 HTML 和 script。

### 2.4 怪獸戰鬥與收藏

```mermaid
classDiagram
	direction LR

	class BattleBloc {
		<<Presentation>>
	}
	class BattleService {
		-CardRepository _cards
		-MonsterSpeciesRepository _species
		-BattleSessionRepository _sessions
		-LearnerProgressRepository _progress
		-BattleSessionFactory _factory
		-EnemySelector _enemySelector
		-ReviewRecorder _recorder
		-UnitOfWork _uow
		-DomainEventBus _bus
		-Clock _clock
		+startBattle(DeckId deckId) Future~BattleSession~
		+answer(BattleSessionId id, int selectedIndex) Future~AnswerOutcome~
	}

	class BattleSession {
		-BattleSessionId _id
		-DeckId _deckId
		-MonsterSpecies _enemy
		-HitPoints _learnerHp
		-HitPoints _enemyHp
		-List~BattleQuestion~ _questions
		-int _currentIndex
		-BattleStatus _status
		-BattleRules _rules
		+currentQuestion() BattleQuestion
		+answer(int selectedIndex, DateTime now) AnswerOutcome
		+status() BattleStatus
		+correctCount() int
		-resolveIfFinished(DateTime now) void
	}
	class BattleQuestion {
		+CardId cardId
		+QuestionDirection direction
		+String prompt
		+List~String~ options
		+int correctIndex
		-int? _answeredIndex
		+answer(int index) bool
		+isAnswered() bool
	}
	class HitPoints {
		<<ValueObject>>
		+int current
		+int max
		+damage(int amount) HitPoints
		+isDepleted() bool
	}
	class BattleRules {
		<<ValueObject>>
		+int questionCount
		+int learnerMaxHp
		+int damagePerCorrect
		+int damagePerWrong
		+defaults() BattleRules$
	}
	class AnswerOutcome {
		<<ValueObject>>
		+CardId cardId
		+bool isCorrect
		+int correctIndex
		+HitPoints learnerHp
		+HitPoints enemyHp
		+BattleStatus status
	}
	class BattleSessionFactory {
		<<DomainService>>
		-Random _random
		+create(DeckId deckId, List~Card~ learnedCards, List~Card~ distractorPool, MonsterSpecies enemy, BattleRules rules) BattleSession
		-buildQuestion(Card card, List~Card~ pool) BattleQuestion
	}
	class EnemySelector {
		<<DomainService>>
		-Random _random
		+select(List~MonsterSpecies~ catalog, PlayerLevel level) MonsterSpecies
	}

	class MonsterSpecies {
		+SpeciesId id
		+String name
		+Rarity rarity
		+int baseHp
		+int attack
		+String spriteAsset
	}
	class MonsterCollection {
		-List~OwnedMonster~ _owned
		+collect(MonsterSpecies species, int expReward, DateTime now) CollectResult
		+owns(SpeciesId id) bool
		+ownedMonsters() List~OwnedMonster~
	}
	class OwnedMonster {
		-SpeciesId _speciesId
		-int _level
		-int _exp
		-DateTime _capturedAt
		+gainExp(int amount) void
	}
	class CollectResult {
		<<ValueObject>>
		+bool isNewCapture
		+OwnedMonster monster
	}

	class BattleStatus {
		<<enumeration>>
		InProgress
		Won
		Lost
		Escaped
	}
	class QuestionDirection {
		<<enumeration>>
		EnToZh
		ZhToEn
	}
	class Rarity {
		<<enumeration>>
		Common
		Rare
		Epic
	}

	class BattleSessionRepository {
		<<interface>>
		+findById(BattleSessionId id) Future~BattleSession?~
		+save(BattleSession session) Future~void~
		+remove(BattleSessionId id) Future~void~
	}
	class MonsterSpeciesRepository {
		<<interface>>
		+findAll() Future~List~MonsterSpecies~~
		+findById(SpeciesId id) Future~MonsterSpecies?~
	}
	class MonsterCollectionRepository {
		<<interface>>
		+load() Future~MonsterCollection~
		+save(MonsterCollection collection) Future~void~
	}
	class InMemoryBattleSessionRepository {
		<<Infrastructure>>
	}
	class AssetMonsterSpeciesRepository {
		<<Infrastructure>>
	}

	BattleBloc --> BattleService
	BattleService --> BattleSessionFactory
	BattleService --> EnemySelector
	BattleService --> ReviewRecorder
	BattleService --> BattleSessionRepository
	BattleService --> MonsterSpeciesRepository
	BattleSessionFactory ..> BattleSession : creates
	BattleSession *-- BattleQuestion
	BattleSession *-- HitPoints
	BattleSession *-- BattleRules
	BattleSession --> MonsterSpecies : enemy
	BattleSession --> BattleStatus
	BattleSession ..> AnswerOutcome
	BattleQuestion --> QuestionDirection
	MonsterSpecies --> Rarity
	MonsterCollection *-- OwnedMonster
	MonsterCollection ..> CollectResult
	BattleSessionRepository <|.. InMemoryBattleSessionRepository
	MonsterSpeciesRepository <|.. AssetMonsterSpeciesRepository
	MonsterCollectionRepository ..> MonsterCollection
```

- **BR-12**：`BattleSessionFactory.create()` 在已學過的卡少於 4 張時拋出 `InsufficientLearnedCardsException`。
- 敵方的 HP 等於 `MonsterSpecies.baseHp`，每答對一題扣 `damagePerCorrect`。
- 戰鬥場次只存在記憶體；中途關掉 App 時該場戰鬥作廢，但已作答的 `ReviewLog` 會保留。

### 2.5 進度、事件與統計

```mermaid
classDiagram
	direction LR

	class DomainEvent {
		<<abstract>>
		+DateTime occurredAt
	}
	class CardReviewed {
		+CardId cardId
		+Rating rating
		+ReviewSource source
		+bool wasNew
		+StudyDay studyDay
	}
	class BattleFinished {
		+BattleSessionId sessionId
		+BattleStatus result
		+SpeciesId enemySpeciesId
		+int correctCount
		+int questionCount
		+StudyDay studyDay
	}
	class ImportCompleted {
		+DeckId deckId
		+ImportReport report
	}
	class DailyQueueCompleted {
		+StudyDay studyDay
	}

	class EventHandler~E~ {
		<<interface>>
		+handle(E event) Future~void~
	}
	class ProgressOnCardReviewedHandler
	class ProgressOnBattleFinishedHandler
	class ProgressOnDailyQueueCompletedHandler
	class CollectOnBattleFinishedHandler

	class LearnerProgress {
		-int _totalExp
		-Streak _streak
		-DailyActivity _today
		+recordReview(CardReviewed event, ExpPolicy policy) void
		+recordBattle(BattleFinished event, ExpPolicy policy) void
		+recordDailyQueueCompleted(StudyDay day, ExpPolicy policy) void
		+level() PlayerLevel
		+streakAsOf(StudyDay today) int
	}
	class Streak {
		<<ValueObject>>
		+int current
		+int longest
		+StudyDay? lastActiveDay
		+registerActivity(StudyDay day) Streak
		+currentAsOf(StudyDay today) int
	}
	class DailyActivity {
		-StudyDay _day
		-int _reviewCount
		-int _newCardCount
		-int _battleCount
		-int _correctCount
		-bool _dailyQueueCompleted
		+addReview(bool isCorrect, bool wasNew) void
		+addBattle() void
		+markDailyQueueCompleted() bool
	}
	class PlayerLevel {
		<<ValueObject>>
		+int value
		+fromTotalExp(int totalExp) PlayerLevel$
		+expRequiredFor(int level) int$
	}
	class ExpPolicy {
		<<ValueObject>>
		+int perCorrectAnswer
		+int perWrongAnswer
		+int battleWon
		+int battleNotWon
		+int dailyQueueCompleted
		+int monsterExpOnWin
		+defaults() ExpPolicy$
	}

	class LearnerProgressRepository {
		<<interface>>
		+load(StudyDay today) Future~LearnerProgress~
		+save(LearnerProgress progress) Future~void~
	}
	class ProgressQueryService {
		-StatsQuery _stats
		-LearnerProgressRepository _progress
		-Clock _clock
		+getSummary() Future~ProgressSummary~
		+getMasteryDistribution(DeckId? deckId) Future~MasteryDistribution~
		+getDueForecast(int days) Future~List~DueForecastEntry~~
		+getActivityHistory(StudyDay from, StudyDay to) Future~List~DailyActivity~~
	}
	class StatsQuery {
		<<interface>>
		+countByMastery(DeckId? deckId) Future~MasteryDistribution~
		+dueCountsByDay(StudyDay from, int days) Future~List~DueForecastEntry~~
		+activities(StudyDay from, StudyDay to) Future~List~DailyActivity~~
	}
	class DriftStatsQuery {
		<<Infrastructure>>
	}
	class MonsterCollectionRepository {
		<<interface>>
	}

	DomainEvent <|-- CardReviewed
	DomainEvent <|-- BattleFinished
	DomainEvent <|-- ImportCompleted
	DomainEvent <|-- DailyQueueCompleted
	EventHandler <|.. ProgressOnCardReviewedHandler
	EventHandler <|.. ProgressOnBattleFinishedHandler
	EventHandler <|.. ProgressOnDailyQueueCompletedHandler
	EventHandler <|.. CollectOnBattleFinishedHandler
	ProgressOnCardReviewedHandler --> LearnerProgressRepository
	ProgressOnBattleFinishedHandler --> LearnerProgressRepository
	CollectOnBattleFinishedHandler ..> MonsterCollectionRepository
	LearnerProgress *-- Streak
	LearnerProgress *-- DailyActivity
	LearnerProgress ..> PlayerLevel
	LearnerProgress ..> ExpPolicy
	ProgressQueryService --> StatsQuery
	ProgressQueryService --> LearnerProgressRepository
	StatsQuery <|.. DriftStatsQuery
```

**預設數值**（可調整）
- `PlayerLevel.expRequiredFor(L) = 50 × L × (L−1)`：Lv2 需 100、Lv3 需 300、Lv4 需 600。
- `ExpPolicy`：答對 +2、答錯 +1、戰鬥勝利 +20、戰鬥未勝 +5、完成每日佇列 +10、勝利時收藏怪獸 +10。
- `BattleRules`：每場 10 題、學習者 3 顆心、每答對扣敵方 1 HP、敵方 HP 5～8（依稀有度）。
- `DailyActivity.markDailyQueueCompleted()` 回傳是否為當天第一次完成，保證每日佇列獎勵一天只發一次。

### 2.6 核心技術流程：一次作答的交易與事件

```mermaid
sequenceDiagram
	participant BL as StudyBloc / BattleService
	participant RR as ReviewRecorder
	participant UOW as UnitOfWork
	participant CR as CardRepository
	participant C as Card
	participant S as Scheduler
	participant LR as ReviewLogRepository
	participant BUS as DomainEventBus
	participant H as ProgressOnCardReviewedHandler

	BL->>RR: record cardId, rating, source
	RR->>UOW: run transaction
	activate UOW
	UOW->>CR: findById cardId
	CR-->>UOW: Card
	UOW->>C: applyReview rating, source, now, scheduler
	C->>S: decide ReviewContext, rating, source, now
	S->>S: ReviewPolicy.forSource 判斷是否重排
	S-->>C: SchedulingDecision
	C-->>UOW: ReviewLog，並暫存 CardReviewed 事件
	UOW->>CR: save Card
	UOW->>LR: append ReviewLog
	UOW->>BUS: publishAll pullDomainEvents
	BUS->>H: handle CardReviewed
	H->>H: LearnerProgress 載入、更新並儲存
	UOW-->>RR: commit
	deactivate UOW
	RR-->>BL: ReviewResult
```

事件在**同一個交易內**同步分派，Card、ReviewLog、LearnerProgress 三者要嘛全部成功、要嘛全部回復（NFR-03）。單機 App 不需要 Outbox 或非同步佇列。

## 3. 設計模式說明

| 模式 | 用在哪裡 | 為什麼採用 | 替代方案與取捨 |
|---|---|---|---|
| **Repository** | 所有聚合根 | Domain 不需要知道 SQL，測試時可換成 in-memory 版本 | DAO：比較簡單，但 Domain 會依賴 drift |
| **Strategy** | `SchedulingAlgorithm`（FSRS） | 演算法可替換或升級，測試可注入假演算法 | 寫死 FSRS：之後換演算法要改 `Card` |
| **Strategy** | `ReviewPolicy`（BR-04） | 「是否重排」依來源不同，新增來源時只要新增 Policy | 在 `Card` 裡寫 if/else：違反 OCP |
| **Adapter / 防腐層** | `ApkgArchiveReader` + `AnkiNoteMapper`、`FsrsAlgorithm`、`FlutterTtsAdapter` | 隔離外部格式和第三方套件 | 直接在 Service 解析 Anki：外部模型滲進領域 |
| **Factory** | `BattleSessionFactory`、`Card.createNew`、`Deck.createXxx` | 建立時就保證不變條件 | 公開建構子：無法保證物件一開始就合法 |
| **Observer（Domain Events）** | `CardReviewed`、`BattleFinished` 等 | 戰鬥與複習不需要知道進度、收藏的存在 | 直接呼叫：Battle 會耦合 Progress |
| **Unit of Work** | `DriftUnitOfWork` | 保證 BR-02 / NFR-03 的原子性 | 各 Repository 自己開交易：無法跨 Repository 一致 |
| **CQRS-lite** | `ProgressQueryService` + `StatsQuery` | 統計直接用 SQL 聚合（NFR-02） | 載入所有聚合再算：效能差 |
| **BLoC（MVVM）** | Presentation 層 | 符合組織規範，UI 與邏輯分離 | Riverpod：同樣可行 |

**刻意不採用**：通用 GameMode 外掛框架（目前只有一種遊戲）、Event Sourcing（`ReviewLog` 已足夠）、Specification 模式（弱點判斷只有一條規則）。

## 4. 核心 Interface 合約

### 4.1 例外類別階層

```dart
/// Base class for all domain rule violations.
sealed class DomainException implements Exception {
	const DomainException(this.message);
	final String message;
}

final class CardNotFoundException extends DomainException { ... }
final class DeckNotFoundException extends DomainException { ... }
final class DeckNotEditableException extends DomainException { ... }        // BR-11
final class InvalidWordContentException extends DomainException { ... }
final class InsufficientLearnedCardsException extends DomainException { ... } // BR-12
final class BattleNotInProgressException extends DomainException { ... }
final class QuestionAlreadyAnsweredException extends DomainException { ... }
final class InvalidStudySettingsException extends DomainException { ... }

/// Infrastructure-level failures surfaced to the application layer.
sealed class InfrastructureException implements Exception { ... }
final class InvalidPackageException extends InfrastructureException { ... }
final class PackageTooLargeException extends InfrastructureException { ... }
final class UnsupportedPackageVersionException extends InfrastructureException { ... }
final class StorageFullException extends InfrastructureException { ... }
final class PersistenceException extends InfrastructureException { ... }
```

### 4.2 Application Service 合約

| 方法 | 輸入 | 輸出 | 前置條件 | 後置條件 | 錯誤情境 |
|---|---|---|---|---|---|
| `StudyService.buildDailyQueue` | `DeckId?` | `ReviewQueue`（Daily） | — | 佇列符合 BR-03 | `PersistenceException` |
| `StudyService.buildWeakQueue` | `DeckId?` | `ReviewQueue`（Weak） | — | 只含符合 BR-05 的卡；無弱點卡時回傳空佇列 | `PersistenceException` |
| `StudyService.submitReview` | `CardId`, `Rating`, `QueueType` | `ReviewResult` | 卡片存在 | Daily→Study、Weak→WeakPractice，交由 `ReviewRecorder.record` | 同 `record` |
| `StudyService.completeDailyQueue` | — | `bool` | — | 今日所有卡組到期數為 0 時發出 `DailyQueueCompleted` 並回傳 true，否則不動作並回傳 false；重複呼叫不重複給獎勵 | `PersistenceException` |
| `ReviewRecorder.record` | `CardId`, `Rating`, `ReviewSource` | `ReviewResult` | 卡片存在 | 同一交易內：更新 Card（若 affectsSchedule）、新增 ReviewLog、處理 `CardReviewed`；失敗全部回復 | `CardNotFoundException`、`StorageFullException`、`PersistenceException` |
| `BattleService.startBattle` | `DeckId` | `BattleSession` | 卡組存在且已學過的卡 ≥ 4 張 | 題數依 `BattleRules`，到期卡優先 | `DeckNotFoundException`、`InsufficientLearnedCardsException` |
| `BattleService.answer` | `BattleSessionId`, `selectedIndex`（0～3） | `AnswerOutcome` | session 為 InProgress 且本題未作答 | 呼叫 `ReviewRecorder.record`（答對 Good、答錯 Again，來源 Battle）；分出勝負時發出 `BattleFinished` | `BattleNotInProgressException`、`QuestionAlreadyAnsweredException`、`RangeError` |
| `ImportDeckService.previewApkg` | 檔案路徑 | `ImportPreview` | 檔案可讀取 | 不寫入任何資料 | `InvalidPackageException`、`PackageTooLargeException`、`UnsupportedPackageVersionException` |
| `ImportDeckService.importApkg` | `ImportApkgCommand` | `ImportReport` | `targetDeckId` 與 `newDeckName` 擇一；欄位索引不超出範圍 | 單一交易；單筆失敗記入報告；致命錯誤全部回復；成功發出 `ImportCompleted` | 同 preview，加上 `DeckNotEditableException`、`StorageFullException` |
| `DeckService.editCard` | `CardId`, `WordContent` | `void` | 卡組 `isContentEditable` | 只更新內容，不影響排程 | `DeckNotEditableException`、`InvalidWordContentException` |
| `DeckService.deleteDeck` | `DeckId` | `void` | UI 已取得使用者確認 | 刪除 Deck、Cards、ReviewLogs、音檔（DB 同交易，音檔 commit 後清除） | `DeckNotFoundException`、`PersistenceException` |
| `BuiltInDeckProvisioner.ensureProvisioned` | — | `void` | App 啟動時呼叫 | 版本較新時更新內容但保留學習狀態；可重複執行 | `PersistenceException` |
| `ProgressQueryService.getSummary` | — | `ProgressSummary` | — | 唯讀；Streak 依今天的 `StudyDay` 計算 | `PersistenceException` |

### 4.3 Domain 層關鍵介面

```dart
/// Strategy for computing the next memory state (FSRS in production).
abstract interface class SchedulingAlgorithm {
	/// Pre: [desiredRetention] in [0.70, 0.97]; [memory] is null only when [state] is New;
	///      [learningStep] is non-null only for Learning / Relearning.
	/// Post: result.dueAt is after [now]; deterministic except Review-interval fuzz.
	SchedulingResult next({
		required MemoryState? memory,
		required CardState state,
		required int? learningStep,
		required Rating rating,
		required DateTime now,
		required double desiredRetention,
	});

	/// Returns recall probability in [0, 1].
	double retrievability(MemoryState memory, DateTime now);
}

/// Decides whether a review should change the card schedule (BR-04).
abstract interface class ReviewPolicy {
	bool shouldReschedule(ReviewContext context, Rating rating);
	static ReviewPolicy forSource(ReviewSource source) => ...;
}

/// Wraps all repository calls in a single database transaction.
abstract interface class UnitOfWork {
	Future<T> run<T>(Future<T> Function() action);
}

/// Synchronous in-process dispatcher; handlers run inside the caller's transaction.
abstract interface class DomainEventBus {
	void subscribe<E extends DomainEvent>(EventHandler<E> handler);
	Future<void> publishAll(List<DomainEvent> events);
}

/// Abstracted for deterministic tests (StudyDay boundary at 04:00 local time).
abstract interface class Clock {
	DateTime now();
}
```

### 4.4 Repository 合約重點

| Repository | 方法 | 合約 |
|---|---|---|
| `CardRepository` | `findDue` | 回傳 `dueAt <= before` 且非 New 的卡，依 dueAt 排序，數量不超過 limit |
| | `findNew` | 回傳 New 的卡，依建立順序排序 |
| | `findLearned` | 回傳非 New 的卡，已到期的排前面（BR-12） |
| | `save` / `saveAll` | upsert；必須在 UnitOfWork 內呼叫 |
| `ReviewLogRepository` | `append` | 只能新增；沒有 update / delete |
| | `findRecentHistories` | 每張卡取最近 windowSize 筆紀錄 |
| `DeckRepository` | `deleteCascade` | 同一交易內刪除 deck、cards、review_logs |
| `LearnerProgressRepository` | `load` | 不存在時回傳初始狀態，以及今天的 `DailyActivity` |

## 5. OOA → OOD 追溯

OOA 名詞全部沿用，以下為**新增**的技術類別：

| OOA 概念 | OOD 新增技術類別 |
|---|---|
| `Scheduler` | `SchedulingAlgorithm`、`FsrsAlgorithm`、`ReviewPolicy`、`ReviewContext`、`SchedulingResult`、`SchedulingDecision` |
| `ReviewLog`（BR-02） | `ReviewRecorder`、`UnitOfWork`、`ReviewResult` |
| `ImportJob` | `ImportDeckService`、`AnkiPackageReader`、`AnkiPackage`、`AnkiNote`、`AnkiMediaFile`、`AnkiNoteMapper`、`FieldMapping`、`ImportPreview`、`ImportApkgCommand`、`NoteMappingResult` |
| `BattleSession` | `BattleService`、`BattleSessionFactory`、`EnemySelector`、`BattleRules`、`AnswerOutcome` |
| `MonsterCollection` | `CollectResult` |
| `LearnerProgress` | `ExpPolicy`、`ProgressQueryService`、`StatsQuery` |
| 業務事件 | 新增 `DailyQueueCompleted` |
| FR-15 | `BuiltInDeckProvisioner`、`WordBankSource` |

| 需求 | 主要類別 |
|---|---|
| FR-01 | `DeckService`、`Deck`、`Card` |
| FR-02 | `ImportDeckService`、`ApkgArchiveReader`、`AnkiNoteMapper` |
| FR-03～05 | `StudyService`、`ReviewQueue`、`Scheduler`、`FsrsAlgorithm` |
| FR-06 | `WeakWordList`、`PracticeReviewPolicy` |
| FR-07、08 | `BattleService`、`BattleSession`、`ReviewRecorder` |
| FR-09、10 | `LearnerProgress`、`ProgressQueryService`、`StatsQuery` |
| FR-11 | `MonsterCollection`、`CollectOnBattleFinishedHandler` |
| FR-12 | `TextToSpeech` port、`FlutterTtsAdapter` |
| FR-13 | `ReminderScheduler` port、`LocalNotificationAdapter` |
| FR-15 | `BuiltInDeckProvisioner` |

## 6. 實作順序

1. **Domain 核心**：`Card`、`Scheduler`、`ReviewPolicy`、`StudyDay`、`ReviewQueue`、`WeakWordList` + 單元測試
2. `ReviewRecorder` + `StudyService` + Drift persistence（加密）+ `FsrsAlgorithm`
3. Import（防腐層）+ `DeckService`（`BuiltInDeckProvisioner` 待確定單字庫來源後實作）
4. Battle + Monster
5. Progress + 統計
6. Presentation（BLoC + UI）
