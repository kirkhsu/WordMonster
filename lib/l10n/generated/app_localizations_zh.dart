// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'WordMonster';

  @override
  String get navToday => '今日';

  @override
  String get navDecks => '卡組';

  @override
  String get todayTitle => '今日學習';

  @override
  String get todayDueCount => '到期複習';

  @override
  String get todayNewCount => '新卡';

  @override
  String get todayReviewedCount => '今日已作答';

  @override
  String get todayStreak => '連續天數';

  @override
  String todayStreakDays(int days) {
    return '$days 天';
  }

  @override
  String todayLevel(int level) {
    return 'Lv $level';
  }

  @override
  String todayExpToNext(int exp) {
    return '距離下一級還差 $exp 經驗值';
  }

  @override
  String get todayStartDaily => '開始今日複習';

  @override
  String get todayAllDone => '今天的卡片都完成了！';

  @override
  String get todayStartWeak => '弱點練習';

  @override
  String get studyTitleDaily => '今日複習';

  @override
  String get studyTitleWeak => '弱點練習';

  @override
  String studyRemaining(int count) {
    return '剩餘 $count 張';
  }

  @override
  String get studyShowAnswer => '顯示答案';

  @override
  String get ratingAgain => '重來';

  @override
  String get ratingHard => '困難';

  @override
  String get ratingGood => '良好';

  @override
  String get ratingEasy => '簡單';

  @override
  String get studyCompletedTitle => '完成！';

  @override
  String studyCompletedSummary(int reviewed, int correct) {
    return '本次作答 $reviewed 張，答對 $correct 張';
  }

  @override
  String get studyNothingToReview => '目前沒有需要複習的卡片';

  @override
  String get studyDailyBonus => '完成今日複習，獲得額外經驗值！';

  @override
  String get studyBackHome => '回到首頁';

  @override
  String get decksTitle => '我的卡組';

  @override
  String get decksEmpty => '還沒有卡組。新增一個卡組，或匯入 Anki 卡組開始學習。';

  @override
  String deckCardCounts(int newCount, int learning, int learned) {
    return '新卡 $newCount・學習中 $learning・已熟練 $learned';
  }

  @override
  String get deckSourceBuiltIn => '內建';

  @override
  String get deckSourceImported => 'Anki 匯入';

  @override
  String get deckSourceUser => '自建';

  @override
  String get deckStudy => '學習此卡組';

  @override
  String get deckAddCard => '新增單字';

  @override
  String get deckDelete => '刪除卡組';

  @override
  String deckDeleteConfirmTitle(String name) {
    return '刪除「$name」？';
  }

  @override
  String get deckDeleteConfirmBody => '卡組內的所有卡片、學習紀錄與音檔都會一併刪除，且無法復原。';

  @override
  String get deckCreate => '新增卡組';

  @override
  String get deckImport => '匯入 Anki 卡組';

  @override
  String get deckNameLabel => '卡組名稱';

  @override
  String get cardHeadword => '單字';

  @override
  String get cardMeaning => '中文釋義';

  @override
  String get cardPartOfSpeech => '詞性';

  @override
  String get cardPhonetic => '音標';

  @override
  String get cardExample => '例句';

  @override
  String get cardAudio => '音檔';

  @override
  String get importTitle => '匯入 Anki 卡組';

  @override
  String get importPickFile => '選擇 .apkg 檔案';

  @override
  String get importReading => '正在讀取卡組…';

  @override
  String importDeckSummary(String deck, int count) {
    return '$deck・共 $count 筆';
  }

  @override
  String get importNoteType => '筆記類型';

  @override
  String importNoteTypeOption(String name, int count) {
    return '$name（$count 筆）';
  }

  @override
  String get importFieldMapping => '欄位對應';

  @override
  String get importFieldNone => '（不使用）';

  @override
  String get importSample => '預覽';

  @override
  String get importDuplicates => '重複單字';

  @override
  String get importDuplicateSkip => '略過';

  @override
  String get importDuplicateOverwrite => '覆蓋內容（保留學習進度）';

  @override
  String get importStart => '開始匯入';

  @override
  String get importRunning => '正在匯入…';

  @override
  String get importDoneTitle => '匯入完成';

  @override
  String importReport(int imported, int skipped, int failed) {
    return '成功 $imported・略過 $skipped・失敗 $failed';
  }

  @override
  String get importFailedNotes => '失敗原因';

  @override
  String get importFailUnsupportedType => '不是所選的筆記類型';

  @override
  String get importFailMissingFields => '欄位數量不足';

  @override
  String get importFailInvalidContent => '單字或釋義空白，或內容過長';

  @override
  String importFailCount(String reason, int count) {
    return '$reason：$count 筆';
  }

  @override
  String get importInvalidMapping => '每個欄位只能對應一個項目';

  @override
  String get importNoUsableNoteType => '這個卡組沒有可匯入的筆記類型';

  @override
  String get errorInvalidPackage => '這不是有效的 Anki 卡組檔案。';

  @override
  String get errorUnsupportedPackage =>
      '這個卡組使用新版 Anki 格式。請在 Anki 匯出時勾選「支援舊版 Anki」後再試一次。';

  @override
  String get errorPackageTooLarge => '檔案太大，無法匯入。';

  @override
  String get errorStorageFull => '裝置儲存空間不足。';

  @override
  String get errorDeckNotEditable => '內建卡組無法修改。';

  @override
  String get errorInvalidWord => '請填寫單字與中文釋義，且每個欄位不可超過長度上限。';

  @override
  String get errorInvalidDeckName => '卡組名稱不可空白，且不可超過 100 個字。';

  @override
  String get errorInvalidSettings => '設定值超出允許範圍。';

  @override
  String get errorUnexpected => '發生未預期的錯誤，請稍後再試。';

  @override
  String get actionCancel => '取消';

  @override
  String get actionSave => '儲存';

  @override
  String get actionDelete => '刪除';

  @override
  String get actionRetry => '重試';

  @override
  String get actionDone => '完成';

  @override
  String get navBattle => '戰鬥';

  @override
  String get navCollection => '圖鑑';

  @override
  String get navProgress => '進度';

  @override
  String get battleLobbyTitle => '選擇戰場';

  @override
  String get battleLobbyHint => '用學過的單字和怪獸戰鬥。答對攻擊怪獸，答錯會受傷。';

  @override
  String battleDeckReady(int count) {
    return '已學過 $count 張，可以出戰';
  }

  @override
  String battleDeckNotReady(int min, int count) {
    return '至少需要 $min 張已學過的卡片（目前 $count 張）';
  }

  @override
  String get battleNoDecks => '還沒有卡組。先到「卡組」新增或匯入單字吧！';

  @override
  String get battleTitle => '怪獸戰鬥';

  @override
  String battleQuestionProgress(int current, int total) {
    return '第 $current / $total 題';
  }

  @override
  String get battlePromptEnToZh => '選出正確的中文意思';

  @override
  String get battlePromptZhToEn => '選出正確的英文單字';

  @override
  String get battleYourHp => '你的生命';

  @override
  String battleEnemyHp(String name) {
    return '$name 的生命';
  }

  @override
  String get battleCorrect => '答對了！造成傷害！';

  @override
  String get battleWrong => '答錯了，受到攻擊！';

  @override
  String get battleNext => '下一題';

  @override
  String get battleSeeResult => '查看結果';

  @override
  String get battleWon => '勝利！';

  @override
  String get battleLost => '落敗……';

  @override
  String get battleEscaped => '怪獸逃走了';

  @override
  String battleCaptured(String name) {
    return '收服了「$name」！';
  }

  @override
  String battleMonsterGrew(String name) {
    return '「$name」獲得了經驗值！';
  }

  @override
  String battleScore(int correct, int total) {
    return '答對 $correct / $total 題';
  }

  @override
  String get battleAgain => '再戰一場';

  @override
  String get battleLeave => '離開';

  @override
  String get errorNotEnoughCards => '這個卡組已學過的卡片不足，無法開始戰鬥。';

  @override
  String get collectionTitle => '怪獸圖鑑';

  @override
  String collectionProgress(int owned, int total) {
    return '已收服 $owned / $total';
  }

  @override
  String get collectionUnknown => '？？？';

  @override
  String collectionLevel(int level) {
    return 'Lv $level';
  }

  @override
  String get rarityCommon => '普通';

  @override
  String get rarityRare => '稀有';

  @override
  String get rarityEpic => '史詩';

  @override
  String get progressTitle => '學習進度';

  @override
  String get progressLevel => '等級';

  @override
  String get progressTotalExp => '總經驗值';

  @override
  String get progressStreak => '連續天數';

  @override
  String get progressLongestStreak => '最長紀錄';

  @override
  String get progressMastery => '熟練度分佈';

  @override
  String get progressMasteryEmpty => '還沒有卡片';

  @override
  String get masteryNew => '新卡';

  @override
  String get masteryLearning => '學習中';

  @override
  String get masteryYoung => '初步熟悉';

  @override
  String get masteryMature => '已熟練';

  @override
  String progressLegendItem(String label, int count, int percent) {
    return '$label $count 張（$percent%）';
  }

  @override
  String get progressRange => '圖表範圍';

  @override
  String get progressRangeWeek => '週';

  @override
  String get progressRangeMonth => '月';

  @override
  String progressForecast(int days) {
    return '未來 $days 天到期';
  }

  @override
  String progressHistory(int days) {
    return '近 $days 天作答';
  }

  @override
  String progressBarTooltip(String date, int count) {
    return '$date：$count 張';
  }

  @override
  String progressChartMax(int count) {
    return '最多 $count';
  }

  @override
  String get progressShowTable => '數據表';

  @override
  String get progressColumnDate => '日期';

  @override
  String get progressColumnCount => '張數';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsStudy => '學習';

  @override
  String get settingsDailyNewLimit => '每日新卡上限';

  @override
  String settingsCardsValue(int count) {
    return '$count 張';
  }

  @override
  String get settingsRetention => '目標記憶率';

  @override
  String get settingsRetentionHint => '越高，複習越頻繁';

  @override
  String settingsPercentValue(int percent) {
    return '$percent%';
  }

  @override
  String get settingsWeakWindow => '弱點判斷：最近作答次數';

  @override
  String settingsTimesValue(int count) {
    return '$count 次';
  }

  @override
  String get settingsWeakThreshold => '弱點判斷：錯誤率門檻';

  @override
  String get settingsReminder => '每日複習提醒';

  @override
  String get settingsReminderTime => '提醒時間';

  @override
  String get settingsReminderUnsupported => '這個平台不支援定時提醒';

  @override
  String get settingsReminderDenied => '沒有取得通知權限，提醒已關閉';

  @override
  String get settingsSaved => '設定已儲存';

  @override
  String get reminderTitle => 'WordMonster';

  @override
  String get reminderBody => '今天的單字在等你，來複習吧！';

  @override
  String get deckBrowse => '瀏覽卡片';

  @override
  String get cardsSearch => '搜尋單字';

  @override
  String get cardsEmpty => '沒有符合的卡片';

  @override
  String get cardsReadOnly => '內建卡組只能瀏覽，不能修改';

  @override
  String get cardEdit => '編輯單字';

  @override
  String get cardDelete => '刪除卡片';

  @override
  String cardDeleteConfirmTitle(String word) {
    return '刪除「$word」？';
  }

  @override
  String get cardDeleteConfirmBody => '這張卡片的學習紀錄會一併刪除，且無法復原。';

  @override
  String get pronounce => '發音';

  @override
  String get pronounceUnavailable => '這張卡片沒有錄音，而且這台裝置不支援語音合成。';

  @override
  String get pronounceExample => '朗讀例句';

  @override
  String get pronounceExampleUnavailable => '這台裝置不支援語音合成，無法朗讀例句。';

  @override
  String get importTarget => '匯入到';

  @override
  String get importTargetNew => '新卡組';

  @override
  String get importDuplicatesHint => '匯入到既有卡組時，已存在的單字會依此設定處理';

  @override
  String get backupSection => '資料備份';

  @override
  String get backupWarning => '備份檔沒有加密，內含你的卡組與學習紀錄，請妥善保管。';

  @override
  String get backupExport => '匯出備份';

  @override
  String get backupRestore => '從備份還原';

  @override
  String get backupWorking => '處理中…';

  @override
  String get backupRestoreConfirmTitle => '從備份還原？';

  @override
  String get backupRestoreConfirmBody =>
      '這台裝置上目前所有的卡組、學習紀錄、怪獸收藏與設定都會被備份內容取代，且無法復原。';

  @override
  String get backupRestoreConfirm => '還原';

  @override
  String backupExported(int decks, int cards) {
    return '已匯出 $decks 個卡組、$cards 張卡片';
  }

  @override
  String backupRestored(int decks, int cards) {
    return '已還原 $decks 個卡組、$cards 張卡片';
  }

  @override
  String get errorInvalidBackup => '這不是有效的 WordMonster 備份檔。';

  @override
  String get errorUnsupportedBackup => '這個備份檔來自較新版本的 WordMonster，請先更新 App。';
}
