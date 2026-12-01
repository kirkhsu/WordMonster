# WordMonster — 階段二：物件導向分析（OOA）

> 狀態：✅ 已確認（2026-12-01）
> 前置文件：[01-srs.md](01-srs.md)

## 0. 本階段決議

| # | 問題 | 決議 |
|---|---|---|
| Q-A | 排程外練習規則 | 遊戲和弱點練習中，答錯一律更新排程；答對只有在卡片已到期時才更新（BR-04） |
| Q-B | 內建單字庫來源 | 採開放授權字表，依程度分級 |
| Q-C | 學習日的日界線 | 凌晨 4:00 換日 |
| Q-D | 匯入時的 Anki 複習歷史 | 第一版一律從 New 開始，歷史轉換放到第二版 |
| Q-E | `.apkg` 媒體檔 | 匯入音檔，圖片先不做 |
| Q-F | 刪除卡組 | 連同卡片、複習紀錄、音檔一起刪除，並先跳出確認視窗 |

## 1. 領域模型名詞字典

### 1.1 Domain Entities

| 編號 | 名稱 | 中文 | 定義 | 關鍵屬性 | 業務規則 |
|---|---|---|---|---|---|
| E-01 | `Learner` | 學習者 | App 的唯一使用者 | learnerId, displayName, studySettings | 一台裝置只有一個 Learner |
| E-02 | `Deck` | 卡組 | 一組單字卡的集合 | deckId, name, deckSource, isContentEditable | BR-11 |
| E-03 | `Card` | 單字卡（聚合根） | 一個單字的內容加上它的記憶排程狀態 | cardId, wordContent, cardState, memoryState, dueAt, reps, lapses | BR-01、BR-02 |
| E-04 | `ReviewLog` | 複習紀錄 | 每次作答的紀錄，只能新增，不能修改 | logId, cardId, rating, reviewSource, reviewedAt, stateBefore, scheduledDays, affectsSchedule | 建立後不可修改 |
| E-05 | `ImportJob` | 匯入作業 | 一次 `.apkg` 匯入的處理過程與結果 | jobId, fileName, targetDeck, duplicatePolicy, status, importReport | BR-10 |
| E-06 | `BattleSession` | 戰鬥場次（聚合根） | 一場怪獸戰鬥 | sessionId, deckId, enemySpecies, learnerHp, enemyHp, questions, battleStatus | BR-04、BR-09 |
| E-07 | `BattleQuestion` | 戰鬥題目 | 戰鬥中的一題四選一 | card, questionDirection, options, correctIndex, answeredIndex, isCorrect | 4 個選項不重複；干擾選項來自同一卡組 |
| E-08 | `MonsterSpecies` | 怪獸種類 | 內建的怪獸圖鑑資料，唯讀 | speciesId, name, rarity, baseHp, attack | 由 App 內建，使用者不可修改 |
| E-09 | `MonsterCollection` | 怪獸收藏 | 學習者已收集的怪獸 | ownedMonsters | BR-08 |
| E-10 | `OwnedMonster` | 擁有的怪獸 | 收藏中的一隻怪獸 | speciesId, level, exp, capturedAt | 同一種類只會有一隻 |
| E-11 | `LearnerProgress` | 學習進度（聚合根） | 經驗值、等級、連續天數與每日活動 | totalExp, playerLevel, streak, dailyActivities | BR-06、BR-07 |
| E-12 | `DailyActivity` | 每日活動 | 某一學習日的活動統計 | studyDay, reviewCount, newCardCount, battleCount, correctCount | 每個 StudyDay 只有一筆 |

### 1.2 Domain Service 與衍生概念

| 編號 | 名稱 | 中文 | 定義 |
|---|---|---|---|
| S-01 | `Scheduler` | 排程器 | 依 FSRS 演算法，從 Rating 算出新的 MemoryState 和 dueAt |
| D-01 | `ReviewQueue` | 複習佇列 | 某個學習日要複習的卡片清單，分 Daily 和 Weak 兩種 |
| D-02 | `WeakWordList` | 弱點單字清單 | 由 ReviewLog 算出的高錯誤率卡片 |
| D-03 | `MasteryDistribution` | 熟練度分佈 | 各 MasteryLevel 的卡片數量 |

### 1.3 Value Objects

| 名稱 | 中文 | 內容 / 值域 | 不變條件 |
|---|---|---|---|
| `WordContent` | 單字內容 | headword, partOfSpeech, meaningZh, phonetic, exampleSentence, audioRef | headword 和 meaningZh 不可為空 |
| `MemoryState` | 記憶狀態 | stability, difficulty, lastReviewedAt | stability 大於 0；difficulty 介於 1 和 10 之間 |
| `Rating` | 評分 | Again=1, Hard=2, Good=3, Easy=4 | — |
| `CardState` | 卡片狀態 | New, Learning, Review, Relearning | New 狀態的卡沒有 MemoryState |
| `ReviewSource` | 作答來源 | Study, WeakPractice, Battle | — |
| `StudySettings` | 學習設定 | dailyNewLimit（預設 20）, desiredRetention（預設 0.90，可設 0.70～0.97）, reminderTime, weakWindowSize（預設 10）, weakThreshold（預設 40%） | 數值要在合法範圍內 |
| `StudyDay` | 學習日 | 本機時區的日期，凌晨 4:00 換日 | — |
| `Streak` | 連續天數 | current, longest, lastActiveDay | current 不大於 longest |
| `PlayerLevel` | 玩家等級 | level，由 totalExp 換算 | level 至少為 1 |
| `HitPoints` | 生命值 | current, max | current 介於 0 和 max 之間 |
| `MasteryLevel` | 熟練度 | New, Learning, Young（間隔 < 21 天）, Mature（間隔 ≥ 21 天） | — |
| `DeckSource` | 卡組來源 | BuiltIn, AnkiImport, UserCreated | — |
| `DuplicatePolicy` | 重複處理策略 | Skip, Overwrite | — |
| `ImportReport` | 匯入報告 | total, imported, skipped, failed, errors | total = imported + skipped + failed |

### 1.4 業務規則（Business Rules）

| 編號 | 規則 |
|---|---|
| BR-01 | Card 的 dueAt 和 MemoryState 只能由 Scheduler 根據 Rating 更新，不能手動修改。 |
| BR-02 | 每次作答一定產生一筆 ReviewLog，並和 Card 狀態更新在同一個交易內完成（對應 NFR-03）。 |
| BR-03 | 每日佇列 = 今日到期的卡 + 新卡；新卡數量為 dailyNewLimit 減去今天已學的新卡數。 |
| BR-04 | **排程外練習規則**（適用 Battle 和 WeakPractice）：答錯時記為 Again 並影響排程；答對且卡片已到期時影響排程；答對但卡片未到期時只寫紀錄，affectsSchedule = false。 |
| BR-05 | 弱點單字：最近 weakWindowSize 次作答的錯誤率不低於 weakThreshold，且至少要有 3 筆紀錄。 |
| BR-06 | Streak：某個學習日只要有至少 1 筆 ReviewLog（任何來源都算）就算有學習；中斷一天，current 就歸零。 |
| BR-07 | 經驗值：每答對一題、贏得戰鬥、完成每日佇列都會獲得經驗值。 |
| BR-08 | 怪獸收集：贏得戰鬥後，敵方怪獸若還沒收集就加入收藏；已收集則讓該 OwnedMonster 獲得經驗值。 |
| BR-09 | 戰鬥：答對扣敵方 HP，答錯扣學習者 HP。敵方 HP 歸零為 Won；學習者 HP 歸零為 Lost；題目用完而敵方未倒為 Escaped（不能收集怪獸，但答對的經驗值照算）。 |
| BR-10 | 匯入：先驗證 `.apkg` 結構，不支援的 Note 類型記入報告；同卡組內 headword 重複時依 DuplicatePolicy 處理；匯入的卡片一律從 New 開始；音檔一併匯入。 |
| BR-11 | 內建卡組（BuiltIn）的單字內容是唯讀的，但學習狀態照常更新。 |
| BR-12 | 戰鬥題目只從已學過（非 New）的卡抽，優先抽已到期的卡。已學過的卡少於 4 張時不能開始戰鬥。 |

### 1.5 業務事件

| 事件 | 觸發時機 | 誰會處理 |
|---|---|---|
| `CardReviewed` | 每次作答，不論來源 | LearnerProgress 更新 DailyActivity、Streak 和經驗值 |
| `BattleFinished` | 戰鬥結束 | LearnerProgress 發放經驗值；MonsterCollection 處理收集 |
| `ImportCompleted` | 匯入完成 | 通知學習者，並更新卡組統計 |
| `DailyQueueCompleted` | 完成當日每日佇列（階段三新增） | LearnerProgress 發放每日佇列獎勵，一天一次 |

## 2. 核心業務流程循序圖

### 2.1 匯入 Anki 卡組（US-01）

```mermaid
sequenceDiagram
	actor L as 學習者 Learner
	participant IJ as 匯入作業 ImportJob
	participant AP as Anki 卡組檔 apkg
	participant D as 卡組 Deck
	participant C as 單字卡 Card

	L->>IJ: 選擇 apkg 檔、目標卡組與重複處理策略
	IJ->>AP: 驗證檔案結構並讀取 Notes
	alt 檔案格式無效
		IJ-->>L: 匯入失敗，回報原因
	else 檔案有效
		loop 每一筆 Anki Note
			IJ->>IJ: 欄位對應轉換為 WordContent
			alt 欄位不足或 Note 類型不支援
				IJ->>IJ: 記入 ImportReport.failed
			else 同卡組內 headword 重複
				IJ->>D: 依 DuplicatePolicy 略過或覆蓋
			else 正常
				IJ->>D: 新增卡片
				D->>C: 建立 Card，狀態為 New
			end
		end
		IJ-->>L: 顯示 ImportReport 並發出 ImportCompleted
	end
```

### 2.2 每日複習與弱點練習（US-02、US-05）

```mermaid
sequenceDiagram
	actor L as 學習者 Learner
	participant Q as 複習佇列 ReviewQueue
	participant C as 單字卡 Card
	participant S as 排程器 Scheduler
	participant RL as 複習紀錄 ReviewLog
	participant P as 學習進度 LearnerProgress

	alt 每日複習 Daily
		L->>Q: 開始今日複習
		Q->>C: 取得到期卡與新卡，依 BR-03
	else 弱點練習 Weak
		L->>Q: 開始弱點練習
		Q->>RL: 計算 WeakWordList，依 BR-05
	end
	loop 佇列中每張卡
		Q-->>L: 顯示單字正面
		L->>C: 翻面並給出 Rating
		alt Daily，或 Weak 且依 BR-04 需更新排程
			C->>S: 傳入 MemoryState、Rating、desiredRetention
			S-->>C: 新的 MemoryState 與 dueAt
		else Weak 答對且未到期
			C->>C: 不變更排程
		end
		C->>RL: 新增紀錄，與 Card 更新同一交易
		RL-->>P: CardReviewed 事件
		P->>P: 更新 DailyActivity、Streak、經驗值
	end
	P-->>L: 顯示本次完成摘要
```

### 2.3 怪獸戰鬥（US-03）

```mermaid
sequenceDiagram
	actor L as 學習者 Learner
	participant B as 戰鬥場次 BattleSession
	participant D as 卡組 Deck
	participant C as 單字卡 Card
	participant S as 排程器 Scheduler
	participant RL as 複習紀錄 ReviewLog
	participant P as 學習進度 LearnerProgress
	participant MC as 怪獸收藏 MonsterCollection

	L->>B: 選擇卡組開始戰鬥
	B->>D: 依 BR-12 抽題，到期卡優先
	B->>B: 指派敵方 MonsterSpecies 並初始化雙方 HP
	loop 直到任一方 HP 歸零或題目用完
		B-->>L: 出題，四選一
		L->>B: 作答
		alt 答對
			B->>B: 敵方 HP 減少
			opt 卡片已到期
				B->>C: Rating 為 Good
				C->>S: 重新排程
			end
		else 答錯
			B->>B: 學習者 HP 減少
			B->>C: Rating 為 Again
			C->>S: 重新排程
		end
		C->>RL: 新增紀錄，來源為 Battle
		RL-->>P: CardReviewed 事件
	end
	B-->>P: BattleFinished 事件
	P->>P: 發放經驗值，依 BR-07
	alt Won
		B-->>MC: BattleFinished 事件
		MC->>MC: 收集新怪獸，或讓已擁有的怪獸獲得經驗值
	else Lost 或 Escaped
		B-->>L: 顯示結果，不能收集
	end
	B-->>L: 顯示正確率、經驗值與收集結果
```

## 3. 概念類別圖

```mermaid
classDiagram
	direction LR

	class Learner {
		learnerId
		displayName
		studySettings
	}
	class StudySettings {
		<<ValueObject>>
		dailyNewLimit
		desiredRetention
		reminderTime
		weakWindowSize
		weakThreshold
	}
	class Deck {
		deckId
		name
		deckSource
		isContentEditable
	}
	class Card {
		<<AggregateRoot>>
		cardId
		cardState
		dueAt
		reps
		lapses
	}
	class WordContent {
		<<ValueObject>>
		headword
		partOfSpeech
		meaningZh
		phonetic
		exampleSentence
		audioRef
	}
	class MemoryState {
		<<ValueObject>>
		stability
		difficulty
		lastReviewedAt
	}
	class ReviewLog {
		logId
		rating
		reviewSource
		reviewedAt
		stateBefore
		scheduledDays
		affectsSchedule
	}
	class Scheduler {
		<<DomainService>>
		FSRS 演算法
	}
	class ReviewQueue {
		<<Derived>>
		studyDay
		queueType
	}
	class WeakWordList {
		<<Derived>>
		windowSize
		threshold
	}
	class ImportJob {
		jobId
		fileName
		duplicatePolicy
		status
	}
	class ImportReport {
		<<ValueObject>>
		total
		imported
		skipped
		failed
		errors
	}
	class BattleSession {
		<<AggregateRoot>>
		sessionId
		learnerHp
		enemyHp
		battleStatus
	}
	class BattleQuestion {
		questionDirection
		options
		correctIndex
		answeredIndex
		isCorrect
	}
	class MonsterSpecies {
		speciesId
		name
		rarity
		baseHp
		attack
	}
	class MonsterCollection {
		<<AggregateRoot>>
	}
	class OwnedMonster {
		level
		exp
		capturedAt
	}
	class LearnerProgress {
		<<AggregateRoot>>
		totalExp
		playerLevel
	}
	class Streak {
		<<ValueObject>>
		current
		longest
		lastActiveDay
	}
	class DailyActivity {
		studyDay
		reviewCount
		newCardCount
		battleCount
		correctCount
	}

	Learner "1" *-- "1" StudySettings
	Learner "1" --> "0..*" Deck : 擁有
	Learner "1" --> "1" LearnerProgress : 擁有
	Learner "1" --> "1" MonsterCollection : 擁有

	Deck "1" *-- "0..*" Card : 包含
	Card "1" *-- "1" WordContent
	Card "1" *-- "0..1" MemoryState
	Card "1" --> "0..*" ReviewLog : 產生

	Scheduler ..> Card : 重新排程
	Scheduler ..> StudySettings : 使用 desiredRetention
	ReviewQueue ..> Card : 選取
	WeakWordList ..> ReviewLog : 分析

	ImportJob "0..*" --> "1" Deck : 匯入至
	ImportJob "1" *-- "1" ImportReport

	BattleSession "0..*" --> "1" Deck : 出題來源
	BattleSession "0..*" --> "1" MonsterSpecies : 敵方怪獸
	BattleSession "1" *-- "1..*" BattleQuestion
	BattleQuestion "0..*" --> "1" Card : 考題

	MonsterCollection "1" *-- "0..*" OwnedMonster
	OwnedMonster "0..*" --> "1" MonsterSpecies : 屬於

	LearnerProgress "1" *-- "1" Streak
	LearnerProgress "1" *-- "0..*" DailyActivity
```

**聚合邊界說明**
- **Card**、**BattleSession**、**LearnerProgress**、**MonsterCollection** 是四個聚合根，彼此之間只用 ID 參照，跨聚合的更新靠業務事件傳遞。
- **Deck** 和 Card 分開成不同聚合，因為一個卡組可能有上萬張卡，不適合整包載入。
