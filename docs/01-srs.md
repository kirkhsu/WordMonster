# WordMonster — 階段一：需求規格與高階架構（SRS）

> 狀態：✅ 已確認（2026-12-01）
>
> 變更紀錄：2026-12-01 FR-15 由 Must 調降為 Should。內建卡組機制已完成（OOD C-52），但還沒有授權清楚的字表；第一版以 Anki 匯入與自建卡組為主要單字來源。

## 0. 專案概述

| 項目 | 內容 |
|---|---|
| 專案名稱 | WordMonster |
| 核心目標 | 透過 Anki 式間隔重複學習法 + 怪獸戰鬥遊戲，提升英文單字能力 |
| 目標使用者 | 中文母語、想背英文單字的學生與上班族 |
| 平台 | Flutter 跨平台行動 App（iOS / Android） |
| 資料策略 | 離線優先，本機 SQLite（SQLCipher 加密），**不做**雲端同步與帳號系統 |

## 1. 邊界問題決議

| # | 問題 | 決議 |
|---|---|---|
| Q1 | 「Anki 單字卡」的意義 | **匯入 Anki `.apkg` 卡組**（AnkiWeb 無公開 API，不做同步） |
| Q2 | 「複習」範圍 | **SRS 每日到期複習 + 弱點練習（錯題本）兩者都要** |
| Q3 | 遊戲結果是否影響 SRS 排程 | **要**（規則見 OOA BR-04） |
| Q4 | 遊戲種類 / 怪獸收集 | **第一版只做「怪獸戰鬥」一種遊戲；要做怪獸收集** |
| Q5 | 技術棧 | **Flutter** |
| Q6 | 帳號與雲端同步 | **不需要** |
| Q7 | SRS 演算法 | **FSRS** |
| Q8 | 內建單字庫 | **要**（採開放授權字表，注意著作權）；優先級已調降為 Should，見 FR-15 |

## 2. 功能性需求（FR）

| 編號 | 模組 | 需求描述 | 優先級 |
|---|---|---|---|
| FR-01 | 卡組管理 | 建立、編輯、刪除卡組（Deck）與單字卡（Card），欄位含單字、詞性、中文釋義、例句、音標 | Must |
| FR-02 | Anki 匯入 | 匯入 Anki `.apkg`，將 Anki 的 Note/Field 對應到 WordMonster 的 Card | Must |
| FR-03 | 卡片學習 | 翻卡學習，使用者自評 Again / Hard / Good / Easy | Must |
| FR-04 | SRS 排程 | 依評分以 FSRS 演算法計算下次複習時間 | Must |
| FR-05 | 每日複習 | 產生「今日到期 + 新卡上限」的複習佇列 | Must |
| FR-06 | 弱點複習 | 把錯誤率高的卡片集中成弱點練習清單 | Must |
| FR-07 | 單字遊戲 | 怪獸戰鬥（四選一選擇題） | Must |
| FR-08 | 遊戲回饋 | 遊戲作答結果寫入作答紀錄並影響 SRS 排程 | Must |
| FR-09 | 進度追蹤 | 每日學習數、連續天數（Streak）、熟練度分佈、各卡組完成度 | Must |
| FR-10 | 統計圖表 | 以週/月顯示學習趨勢與未來到期預測 | Should |
| FR-11 | 遊戲化 | 經驗值、等級、怪獸收集 | Should |
| FR-12 | 發音 | 透過 TTS 朗讀單字和例句 | Should |
| FR-13 | 提醒 | 每日複習提醒的本機推播 | Should |
| FR-14 | 匯出備份 | 匯出學習資料（無雲端同步，這是唯一的資料保全方式） | Should |
| FR-15 | 內建單字庫 | 內建開放授權的分級單字卡組（國中、高中、多益等） | Should（2026-12-01 由 Must 調降） |

## 3. 非功能性需求（NFR）

| 編號 | 類別 | 需求描述 |
|---|---|---|
| NFR-01 | 離線可用 | 學習、遊戲、複習、統計都不需要網路 |
| NFR-02 | 效能 | 冷啟動 2 秒內；翻卡和作答回饋 100ms 內；匯入 1 萬張卡 15 秒內 |
| NFR-03 | 資料完整性 | 評分和排程更新放在同一個交易內，App 當掉也不會出現「有紀錄但沒排程」 |
| NFR-04 | 安全性 | 本機資料庫用 SQLCipher 加密，金鑰存在 Keychain / Keystore；匯入檔案要驗證格式，防止惡意 zip 或 SQL |
| NFR-05 | 擴充性 | 新增遊戲模式或排程演算法時，不需要修改既有核心類別（OCP） |
| NFR-06 | 可測試性 | Domain 層不依賴框架；SRS 相關邏輯單元測試覆蓋率至少 90% |
| NFR-07 | 架構 | Clean Architecture，展示層用 MVVM / BLoC |
| NFR-08 | 易用性 | 支援深色模式和字級調整，單手可操作 |
| NFR-09 | 健壯性 | 匯入失敗時可回復；部分欄位錯誤會產生錯誤報告，不會整批失敗 |

## 4. 使用者情境（User Stories）

**US-01 匯入 Anki 卡組**
As a 已經在用 Anki 的學習者, I want 匯入我的 `.apkg` 檔, so that 不用重新建立單字卡。
- 匯入後卡片數量和原卡組一致，失敗的筆數會列在報告中。
- 同一份卡組重複匯入時，依「略過 / 覆蓋」策略處理。

**US-02 每日複習**
As a 學習者, I want 每天打開 App 就看到今天該複習的卡片, so that 依遺忘曲線有效記憶。
- 佇列只含今日到期的卡，加上不超過每日上限的新卡。
- 評分後，下次複習日期依演算法更新，並留下複習紀錄（ReviewLog）。

**US-03 怪獸戰鬥遊戲**
As a 覺得背單字無聊的學習者, I want 用單字答題攻擊怪獸, so that 以遊戲方式提升學習動機。
- 題目來自選定卡組，四個選項不重複，干擾選項來自同一卡組。
- 答對造成傷害、答錯扣血；戰鬥結束顯示正確率和獲得的經驗值；勝利可收集怪獸。

**US-04 查看進度**
As a 學習者, I want 看到連續學習天數和熟練度分佈, so that 知道自己的進步。
- Streak 以學習日（凌晨 4:00 換日）計算，當天有完成至少 1 次作答才算。
- 熟練度分為 New / Learning / Young / Mature 四級。

**US-05 弱點複習**
As a 學習者, I want 集中練習常答錯的單字, so that 補強弱點。
- 弱點的定義：最近 N 次作答錯誤率超過 X%（N、X 可設定）。

## 5. 高階系統架構圖

### 5.1 系統情境圖（Context）

```mermaid
flowchart LR
	Learner(["👤 學習者 Learner"])

	subgraph WM["WordMonster App"]
		App["WordMonster 行動應用程式"]
	end

	AnkiFile[/"Anki 卡組檔 .apkg"/]
	WordBank[/"內建單字庫 - 開放授權"/]
	TTS["系統 TTS 引擎"]
	Notify["系統本機推播服務"]

	Learner -->|"學習 / 遊戲 / 查看進度"| App
	AnkiFile -->|"匯入"| App
	WordBank -->|"隨 App 打包"| App
	App -->|"朗讀單字"| TTS
	App -->|"排程複習提醒"| Notify
```

### 5.2 App 內部分層與模組（Clean Architecture）

```mermaid
flowchart TB
	subgraph Presentation["Presentation 層 - MVVM / BLoC"]
		UI_Deck["卡組畫面"]
		UI_Study["學習 / 複習畫面"]
		UI_Game["遊戲畫面"]
		UI_Stats["進度統計畫面"]
	end

	subgraph Application["Application 層 - Use Cases"]
		UC_Import["匯入卡組"]
		UC_Review["執行複習"]
		UC_Game["進行遊戲"]
		UC_Progress["計算進度"]
	end

	subgraph Domain["Domain 層 - 純業務邏輯"]
		D_Card["卡組與卡片 Deck / Card"]
		D_SRS["排程 Scheduler"]
		D_Game["遊戲 BattleSession"]
		D_Progress["進度 LearnerProgress"]
	end

	subgraph Infra["Infrastructure 層"]
		I_DB[("SQLite + SQLCipher")]
		I_Anki["Anki 匯入器 - 防腐層"]
		I_TTS["TTS Adapter"]
		I_Notify["Notification Adapter"]
	end

	Presentation --> Application
	Application --> Domain
	Infra -->|"實作 Domain 定義的介面"| Domain
	Application -.->|"透過介面呼叫"| Infra
```

依賴方向是由外向內，Domain 層不依賴任何框架。Anki 的資料格式只經過防腐層（Anti-Corruption Layer）轉換，不會滲進 Domain。
