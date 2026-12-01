# WordMonster — 階段五：架構審查與重構（Review & Refactor）

> 狀態：✅ 審查完成；重構 R1、R2、R3、R4、R8 已執行並驗證（2026-12-01）
> 審查對象：階段三 OOD（[03-ood.md](03-ood.md)）× 階段四 OOP（`lib/`，含 C-1～C-40 已確認變更）
> 方法：以工具取得客觀證據（import 依賴分析、未使用成員掃描、方法長度、例外型別追蹤），再逐項判斷。

## 1. 總評

| 面向 | 評等 | 摘要 |
|---|---|---|
| 分層依賴方向 | ✅ 良好 | Domain 無任何外部依賴；Application 不依賴 Infrastructure／Flutter；Infrastructure 不依賴 Presentation；Presentation 不直接依賴 Infrastructure |
| Domain 模組內聚 | ⚠️ 需改善 | 5 條模組層級循環依賴，源自 2 個根因（§3） |
| OOD ↔ OOP 一致性 | ✅ 大致一致 | 40 項變更皆已記錄確認；2 處文件命名落差、1 處合約未落實（§2） |
| SOLID | ✅ 良好 | 1 處胖介面、1 處 Service Locator 隱性依賴（§4） |
| 過度設計／無用程式碼 | ⚠️ 輕微 | 6 個無呼叫者的成員（§5） |
| 錯誤處理與可診斷性 | ❌ 需改善 | 資料庫錯誤未轉換（違反 OOD 合約，磁碟滿無法識別）；全專案沒有 logging（§6） |
| 測試 | ✅ 良好 | 258 單元／Widget 測試 + 2 個 Linux 實機整合測試；SRS 核心覆蓋率 99%+ |

## 2. OOD ↔ OOP 一致性

### 2.1 已實作且一致

OOA 名詞字典 E-01～E-12、全部 Value Object、BR-01～BR-12、四個業務事件皆有對應類別，名稱未變（Dart 語法調整 D-1～D-10 已確認）。

### 2.2 落差

| # | OOD 寫法 | 實作 | 判斷 | 建議 |
|---|---|---|---|---|
| G-1 | OOD 1.1：`SecureKeyProvider` | `DatabaseKeyProvider` + `SecretStore` port + `FlutterSecureSecretStore` | 命名漂移，未經記錄 | 更新 OOD 文件（實作名稱更精確，不改程式） |
| G-2 | OOD 4.2：Repository 錯誤以 `PersistenceException` 回報 | `PersistenceException` 宣告了但**從未拋出**；drift 的 `SqliteException`／`DriftRemoteException` 原樣外洩 | **合約未落實** | 重構 R2 |
| G-3 | OOD 1.1 分層圖：Presentation → Application | 16 個 Presentation 檔案直接 import Domain（顯示 `Card`、`Rating` 等） | Clean Architecture 允許外層依賴內層 | 更新 OOD 圖（加上 Presentation → Domain 唯讀箭頭） |
| G-4 | OOD 2.2／2.5：`TextToSpeech`、`ReminderScheduler`、`BuiltInDeckProvisioner` 等 | 未實作 | 功能缺口（已列於 04-oop 3D.5），非設計問題 | 列入後續迭代 |

## 3. Domain 循環依賴（工具分析結果）

```mermaid
flowchart LR
	subgraph 現況
		card --> review
		review -->|"ReviewLog 用 CardState"| card
		card --> scheduling
		scheduling -->|"CardState、MemoryState"| card
		scheduling -->|"Rating、ReviewSource"| review
		battle -->|"EnemySelector 用 PlayerLevel"| progress
		monster -->|"OwnedMonster 用 PlayerLevel"| progress
		progress -->|"BattleFinished"| battle
		battle --> monster
	end
```

| 循環 | 根因 |
|---|---|
| card ↔ review、card ↔ scheduling、card → scheduling → review → card | 四個共用值物件 `CardState`、`MemoryState`、`Rating`、`ReviewSource` 分散在三個資料夾 |
| battle ↔ progress、battle → monster → progress → battle | 學習者與怪獸共用的等級曲線 `PlayerLevel` 放在 progress，而 progress 又依賴 battle 的事件 |

**影響**：目前全部透過 `domain.dart` barrel 匯入，不影響編譯；但模組邊界失去意義，之後若拆分 package 或做模組化測試會卡住。

## 4. SOLID

| 原則 | 觀察 | 判斷 |
|---|---|---|
| S | `ApkgArchiveReader`（413 行）同時處理 zip 驗證、解壓、collection 解析；`ImportDeckService`（261 行）處理預覽、匯入、音檔、卡組決定 | 可接受：職責仍是「讀 Anki 套件」「匯入」，方法皆 < 55 行 |
| O | `ReviewPolicy.forSource` 以 switch 對應來源 | 可接受：`ReviewSource` 是封閉 enum，switch 有完備性檢查 |
| L | 所有介面實作皆無收窄前置條件 | ✅ |
| I | `CardRepository` 有 11 個方法，各使用者只用其中一部分（Battle 2 個、Import 3 個） | 輕微胖介面；移除未使用的 2 個後為 9 個，暫不拆分 |
| D | Presentation 在 `BlocProvider.create` 內呼叫 `locator()`（Service Locator） | 依賴隱性化；但測試已透過同一個 `configureDependencies` 組裝，**不建議現在改**（見 R5） |

## 5. 過度設計與無用程式碼

工具掃描「宣告了但正式程式碼沒有呼叫者」的公開成員：

| 成員 | 狀況 | 建議 |
|---|---|---|
| `CardRepository.existsHeadword` | 已被 `findHeadwordIndex`（C-7）取代 | 移除 |
| `CardRepository.findByIds` | 從未使用 | 移除 |
| `DeckRepository.findBuiltInByName` | 預留給未實作的內建單字庫 | 移除，實作單字庫時再加 |
| `ImportJob.fail()`、`ImportStatus.failed` | 從未呼叫（失敗時整個交易回復，Job 不保存） | 移除 |
| `MasteryDistribution.countOf` | 從未使用 | 移除 |
| `SchedulingAlgorithm.retrievability` | OOD 預留，沒有呼叫者 | **保留**：未來「預估記憶率」統計會用到，實作已有測試 |

**刻意保留、不視為過度設計**：`ReviewPolicy`／`SchedulingDecision`（BR-04 的核心）、`DomainEventBus`（解耦 Battle 與 Progress／Collection，已有 4 個訂閱者）、`StatsQuery`（CQRS-lite，效能需求）、`ImportCompleted` 事件（目前無訂閱者，但 OOA 已定義用途，成本極低）。

**重複的業務規則**：熟練度分級（21 天門檻）同時存在於 `MasteryLevel.from`（Dart）與 `DriftStatsQuery`（SQL CASE）。兩邊共用 `MasteryLevel.matureIntervalDays` 常數且各有測試，風險已控制；`Card.masteryLevel` 在正式程式碼中未被使用。暫不處理。

## 6. 錯誤處理與可診斷性

| # | 問題 | 影響 | 違反 |
|---|---|---|---|
| E-1 | 資料庫錯誤原樣外洩：磁碟滿（SQLITE_FULL）不會變成 `StorageFullException` | 使用者只看到「發生未預期的錯誤」，不知道是空間不足 | OOD 4.2 合約；組織規範「儲存空間耗盡須妥善處理」 |
| E-2 | 全專案沒有 logging；各 Cubit／Bloc 的 `catch` 只轉成畫面訊息 | 實機問題無從追查（例如 Linux 匯入變慢就是靠臨時探測才找到） | 組織規範「log 一律英文」隱含需要 log |
| E-3 | 匯入在 UI isolate 執行，以每 100 筆讓出事件迴圈 | 每段約 45 ms，低階手機可能掉幀 | NFR-02 已達標；屬體驗優化 |

## 7. 重構建議

| # | 優先 | 風險 | 內容 | 預估影響範圍 |
|---|---|---|---|---|
| **R1** | 高 | 低 | 消除 Domain 循環依賴：`CardState`、`MemoryState`、`Rating`、`ReviewSource` 移到新模組 `domain/srs/`；`PlayerLevel` 移到 `domain/shared/` | 移動 5 個檔案、修改模組內相對 import；`domain.dart` 對外匯出不變，Application 以外零修改 |
| **R2** | 高 | 低 | 在 `DriftUnitOfWork` 與 Repository 邊界轉換資料庫錯誤：SQLITE_FULL → `StorageFullException`，其他 → `PersistenceException`（保留原因供 log） | `DriftUnitOfWork` + 一個轉換函式 + 測試 |
| **R3** | 中 | 低 | 加入 `package:logging`：`main()` 設定根 logger；Cubit／Bloc 的錯誤邊界記錄英文 log（只記錄例外類型與堆疊，不記錄單字內容、金鑰、路徑等個資） | 新增 1 個 helper，修改約 8 個 catch 區塊 |
| **R4** | 中 | 低 | 移除 §5 的 5 個無用成員及其實作 | 介面 + 實作 + 相關測試 |
| R5 | 低 | 中 | 以建構子注入取代 Widget 內的 `locator()` | 涉及全部頁面；**不建議現在做**，效益有限 |
| R6 | 低 | 中 | 匯入改在背景 isolate 執行 | 待 Android／iOS 實機量測後再決定 |
| R7 | 低 | 低 | 拆分過長的 `build`（匯入預覽 84 行、進度頁 72 行）為子元件 | 純可讀性 |
| R8 | — | 無 | 更新 OOD 文件：G-1 命名、G-3 依賴箭頭 | 只改文件 |

### 7.1 R1 修改前後

```mermaid
flowchart LR
	subgraph 修改後
		card2[card] --> srs
		card2 --> review2[review]
		card2 --> scheduling2[scheduling]
		review2 --> srs
		scheduling2 --> srs
		battle2[battle] --> monster2[monster]
		battle2 --> shared2[shared]
		monster2 --> shared2
		progress2[progress] --> battle2
		progress2 --> shared2
	end
```

```dart
// Before: lib/domain/review/review_log.dart
import '../card/card_state.dart';          // review -> card  (cycle with card -> review)

// After
import '../srs/card_state.dart';           // review -> srs   (srs depends on nothing)
```

```dart
// Before: lib/domain/monster/monster_collection.dart
import '../progress/player_level.dart';    // monster -> progress -> battle -> monster

// After
import '../shared/player_level.dart';      // shared level curve, no cycle
```

### 7.2 R2 修改前後

```dart
// Before: lib/infrastructure/persistence/drift_unit_of_work.dart
@override
Future<T> run<T>(Future<T> Function() action) => _db.transaction(action);

// After
@override
Future<T> run<T>(Future<T> Function() action) async {
	try {
		return await _db.transaction(action);
	} on Object catch (error, stackTrace) {
		// Domain / application errors pass through unchanged.
		final translated = translatePersistenceError(error);
		if (identical(translated, error)) {
			rethrow;
		}
		Error.throwWithStackTrace(translated, stackTrace);
	}
}

/// SQLITE_FULL (13) -> StorageFullException; other SQLite failures ->
/// PersistenceException. Unwraps DriftRemoteException from the background isolate.
Object translatePersistenceError(Object error) { ... }
```

### 7.3 R3 修改前後

```dart
// Before: lib/presentation/study/study_bloc.dart
} catch (error) {
	emit(StudyFailure(error));
}

// After
} catch (error, stackTrace) {
	reportError('StudyBloc.submitReview', error, stackTrace); // English, no user content
	emit(StudyFailure(error));
}
```

## 8. 建議執行順序

R1 → R2 → R3 → R4 → R8。每一項完成後執行 `flutter analyze`、全部測試，以及 Linux 整合測試；R1 另以 §3 的依賴分析腳本確認循環歸零。

## 9. 重構執行結果

| # | 結果 | 驗證 |
|---|---|---|
| R1 | 5 個檔案移至 `domain/srs/`、`domain/shared/`，12 個檔案的相對 import 以腳本解析後重寫；`domain.dart` 對外匯出不變 | 依賴分析：Domain 循環依賴 **5 → 0** |
| R2 | 新增 `PersistenceErrorInterceptor`（drift `QueryInterceptor`），涵蓋所有查詢、寫入、批次、開啟與提交；比原建議只包 `DriftUnitOfWork` 更完整，交易外的讀取也會轉換 | 6 個新測試，含以 `PRAGMA max_page_count` 製造**真實 SQLITE_FULL**、並經由正式環境的背景 isolate 回傳；確認錯誤訊息不含 SQL 參數 |
| R3 | `package:logging`；`main()` 送往 `dart:developer`（release 僅 WARNING 以上）；12 個 UI 錯誤邊界呼叫 `reportError`；匯入媒體索引損壞時記錄警告 | 4 個新測試，含「`FileSystemException` 的路徑不進 log」 |
| R4 | 移除 6 個無用成員；`existsHeadword` 的「不分大小寫、限同卡組」規則改由 `findHeadwordIndex` 測試覆蓋 | 無殘留引用 |
| R8 | OOD 補上 C-41～C-45、修正分層圖與類別圖 | — |

**整體驗證**

| 項目 | 重構前 | 重構後 |
|---|---|---|
| `flutter analyze` | No issues | No issues |
| 測試 | 258 通過 | **267** 通過（+10 新增、−1 移除） |
| 覆蓋率（不含產生碼與 `main.dart`） | — | 91.4% |
| Domain 循環依賴 | 5 | **0** |
| Linux 實機整合測試 | 2 / 2 通過 | 2 / 2 通過（GRE 匯入 3.7 秒） |

**延後項目**：R5（建構子注入取代 Service Locator）、R6（匯入移至背景 isolate，待行動裝置量測）、R7（拆分過長的 build 方法）。
