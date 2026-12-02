import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('zh')];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'WordMonster'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In zh, this message translates to:
  /// **'今日'**
  String get navToday;

  /// No description provided for @navDecks.
  ///
  /// In zh, this message translates to:
  /// **'卡組'**
  String get navDecks;

  /// No description provided for @todayTitle.
  ///
  /// In zh, this message translates to:
  /// **'今日學習'**
  String get todayTitle;

  /// No description provided for @todayDueCount.
  ///
  /// In zh, this message translates to:
  /// **'到期複習'**
  String get todayDueCount;

  /// No description provided for @todayNewCount.
  ///
  /// In zh, this message translates to:
  /// **'新卡'**
  String get todayNewCount;

  /// No description provided for @todayReviewedCount.
  ///
  /// In zh, this message translates to:
  /// **'今日已作答'**
  String get todayReviewedCount;

  /// No description provided for @todayStreak.
  ///
  /// In zh, this message translates to:
  /// **'連續天數'**
  String get todayStreak;

  /// No description provided for @todayStreakDays.
  ///
  /// In zh, this message translates to:
  /// **'{days} 天'**
  String todayStreakDays(int days);

  /// No description provided for @todayLevel.
  ///
  /// In zh, this message translates to:
  /// **'Lv {level}'**
  String todayLevel(int level);

  /// No description provided for @todayExpToNext.
  ///
  /// In zh, this message translates to:
  /// **'距離下一級還差 {exp} 經驗值'**
  String todayExpToNext(int exp);

  /// No description provided for @todayStartDaily.
  ///
  /// In zh, this message translates to:
  /// **'開始今日複習'**
  String get todayStartDaily;

  /// No description provided for @todayAllDone.
  ///
  /// In zh, this message translates to:
  /// **'今天的卡片都完成了！'**
  String get todayAllDone;

  /// No description provided for @todayStartWeak.
  ///
  /// In zh, this message translates to:
  /// **'弱點練習'**
  String get todayStartWeak;

  /// No description provided for @studyTitleDaily.
  ///
  /// In zh, this message translates to:
  /// **'今日複習'**
  String get studyTitleDaily;

  /// No description provided for @studyTitleWeak.
  ///
  /// In zh, this message translates to:
  /// **'弱點練習'**
  String get studyTitleWeak;

  /// No description provided for @studyRemaining.
  ///
  /// In zh, this message translates to:
  /// **'剩餘 {count} 張'**
  String studyRemaining(int count);

  /// No description provided for @studyShowAnswer.
  ///
  /// In zh, this message translates to:
  /// **'顯示答案'**
  String get studyShowAnswer;

  /// No description provided for @ratingAgain.
  ///
  /// In zh, this message translates to:
  /// **'重來'**
  String get ratingAgain;

  /// No description provided for @ratingHard.
  ///
  /// In zh, this message translates to:
  /// **'困難'**
  String get ratingHard;

  /// No description provided for @ratingGood.
  ///
  /// In zh, this message translates to:
  /// **'良好'**
  String get ratingGood;

  /// No description provided for @ratingEasy.
  ///
  /// In zh, this message translates to:
  /// **'簡單'**
  String get ratingEasy;

  /// No description provided for @studyCompletedTitle.
  ///
  /// In zh, this message translates to:
  /// **'完成！'**
  String get studyCompletedTitle;

  /// No description provided for @studyCompletedSummary.
  ///
  /// In zh, this message translates to:
  /// **'本次作答 {reviewed} 張，答對 {correct} 張'**
  String studyCompletedSummary(int reviewed, int correct);

  /// No description provided for @studyNothingToReview.
  ///
  /// In zh, this message translates to:
  /// **'目前沒有需要複習的卡片'**
  String get studyNothingToReview;

  /// No description provided for @studyDailyBonus.
  ///
  /// In zh, this message translates to:
  /// **'完成今日複習，獲得額外經驗值！'**
  String get studyDailyBonus;

  /// No description provided for @studyBackHome.
  ///
  /// In zh, this message translates to:
  /// **'回到首頁'**
  String get studyBackHome;

  /// No description provided for @decksTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的卡組'**
  String get decksTitle;

  /// No description provided for @decksEmpty.
  ///
  /// In zh, this message translates to:
  /// **'還沒有卡組。新增一個卡組，或匯入 Anki 卡組開始學習。'**
  String get decksEmpty;

  /// No description provided for @deckCardCounts.
  ///
  /// In zh, this message translates to:
  /// **'新卡 {newCount}・學習中 {learning}・已熟練 {learned}'**
  String deckCardCounts(int newCount, int learning, int learned);

  /// No description provided for @deckSourceBuiltIn.
  ///
  /// In zh, this message translates to:
  /// **'內建'**
  String get deckSourceBuiltIn;

  /// No description provided for @deckSourceImported.
  ///
  /// In zh, this message translates to:
  /// **'Anki 匯入'**
  String get deckSourceImported;

  /// No description provided for @deckSourceUser.
  ///
  /// In zh, this message translates to:
  /// **'自建'**
  String get deckSourceUser;

  /// No description provided for @deckStudy.
  ///
  /// In zh, this message translates to:
  /// **'學習此卡組'**
  String get deckStudy;

  /// No description provided for @deckAddCard.
  ///
  /// In zh, this message translates to:
  /// **'新增單字'**
  String get deckAddCard;

  /// No description provided for @deckDelete.
  ///
  /// In zh, this message translates to:
  /// **'刪除卡組'**
  String get deckDelete;

  /// No description provided for @deckDeleteConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'刪除「{name}」？'**
  String deckDeleteConfirmTitle(String name);

  /// No description provided for @deckDeleteConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'卡組內的所有卡片、學習紀錄與音檔都會一併刪除，且無法復原。'**
  String get deckDeleteConfirmBody;

  /// No description provided for @deckCreate.
  ///
  /// In zh, this message translates to:
  /// **'新增卡組'**
  String get deckCreate;

  /// No description provided for @deckImport.
  ///
  /// In zh, this message translates to:
  /// **'匯入 Anki 卡組'**
  String get deckImport;

  /// No description provided for @deckNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'卡組名稱'**
  String get deckNameLabel;

  /// No description provided for @cardHeadword.
  ///
  /// In zh, this message translates to:
  /// **'單字'**
  String get cardHeadword;

  /// No description provided for @cardMeaning.
  ///
  /// In zh, this message translates to:
  /// **'中文釋義'**
  String get cardMeaning;

  /// No description provided for @cardPartOfSpeech.
  ///
  /// In zh, this message translates to:
  /// **'詞性'**
  String get cardPartOfSpeech;

  /// No description provided for @cardPhonetic.
  ///
  /// In zh, this message translates to:
  /// **'音標'**
  String get cardPhonetic;

  /// No description provided for @cardExample.
  ///
  /// In zh, this message translates to:
  /// **'例句'**
  String get cardExample;

  /// No description provided for @cardAudio.
  ///
  /// In zh, this message translates to:
  /// **'音檔'**
  String get cardAudio;

  /// No description provided for @importTitle.
  ///
  /// In zh, this message translates to:
  /// **'匯入 Anki 卡組'**
  String get importTitle;

  /// No description provided for @importPickFile.
  ///
  /// In zh, this message translates to:
  /// **'選擇 .apkg 檔案'**
  String get importPickFile;

  /// No description provided for @importReading.
  ///
  /// In zh, this message translates to:
  /// **'正在讀取卡組…'**
  String get importReading;

  /// No description provided for @importDeckSummary.
  ///
  /// In zh, this message translates to:
  /// **'{deck}・共 {count} 筆'**
  String importDeckSummary(String deck, int count);

  /// No description provided for @importNoteType.
  ///
  /// In zh, this message translates to:
  /// **'筆記類型'**
  String get importNoteType;

  /// No description provided for @importNoteTypeOption.
  ///
  /// In zh, this message translates to:
  /// **'{name}（{count} 筆）'**
  String importNoteTypeOption(String name, int count);

  /// No description provided for @importFieldMapping.
  ///
  /// In zh, this message translates to:
  /// **'欄位對應'**
  String get importFieldMapping;

  /// No description provided for @importFieldNone.
  ///
  /// In zh, this message translates to:
  /// **'（不使用）'**
  String get importFieldNone;

  /// No description provided for @importSample.
  ///
  /// In zh, this message translates to:
  /// **'預覽'**
  String get importSample;

  /// No description provided for @importDuplicates.
  ///
  /// In zh, this message translates to:
  /// **'重複單字'**
  String get importDuplicates;

  /// No description provided for @importDuplicateSkip.
  ///
  /// In zh, this message translates to:
  /// **'略過'**
  String get importDuplicateSkip;

  /// No description provided for @importDuplicateOverwrite.
  ///
  /// In zh, this message translates to:
  /// **'覆蓋內容（保留學習進度）'**
  String get importDuplicateOverwrite;

  /// No description provided for @importStart.
  ///
  /// In zh, this message translates to:
  /// **'開始匯入'**
  String get importStart;

  /// No description provided for @importRunning.
  ///
  /// In zh, this message translates to:
  /// **'正在匯入…'**
  String get importRunning;

  /// No description provided for @importDoneTitle.
  ///
  /// In zh, this message translates to:
  /// **'匯入完成'**
  String get importDoneTitle;

  /// No description provided for @importReport.
  ///
  /// In zh, this message translates to:
  /// **'成功 {imported}・略過 {skipped}・失敗 {failed}'**
  String importReport(int imported, int skipped, int failed);

  /// No description provided for @importFailedNotes.
  ///
  /// In zh, this message translates to:
  /// **'失敗原因'**
  String get importFailedNotes;

  /// No description provided for @importFailUnsupportedType.
  ///
  /// In zh, this message translates to:
  /// **'不是所選的筆記類型'**
  String get importFailUnsupportedType;

  /// No description provided for @importFailMissingFields.
  ///
  /// In zh, this message translates to:
  /// **'欄位數量不足'**
  String get importFailMissingFields;

  /// No description provided for @importFailInvalidContent.
  ///
  /// In zh, this message translates to:
  /// **'單字或釋義空白，或內容過長'**
  String get importFailInvalidContent;

  /// No description provided for @importFailCount.
  ///
  /// In zh, this message translates to:
  /// **'{reason}：{count} 筆'**
  String importFailCount(String reason, int count);

  /// No description provided for @importInvalidMapping.
  ///
  /// In zh, this message translates to:
  /// **'每個欄位只能對應一個項目'**
  String get importInvalidMapping;

  /// No description provided for @importNoUsableNoteType.
  ///
  /// In zh, this message translates to:
  /// **'這個卡組沒有可匯入的筆記類型'**
  String get importNoUsableNoteType;

  /// No description provided for @errorInvalidPackage.
  ///
  /// In zh, this message translates to:
  /// **'這不是有效的 Anki 卡組檔案。'**
  String get errorInvalidPackage;

  /// No description provided for @errorUnsupportedPackage.
  ///
  /// In zh, this message translates to:
  /// **'這個卡組使用新版 Anki 格式。請在 Anki 匯出時勾選「支援舊版 Anki」後再試一次。'**
  String get errorUnsupportedPackage;

  /// No description provided for @errorPackageTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'檔案太大，無法匯入。'**
  String get errorPackageTooLarge;

  /// No description provided for @errorStorageFull.
  ///
  /// In zh, this message translates to:
  /// **'裝置儲存空間不足。'**
  String get errorStorageFull;

  /// No description provided for @errorDeckNotEditable.
  ///
  /// In zh, this message translates to:
  /// **'內建卡組無法修改。'**
  String get errorDeckNotEditable;

  /// No description provided for @errorInvalidWord.
  ///
  /// In zh, this message translates to:
  /// **'請填寫單字與中文釋義，且每個欄位不可超過長度上限。'**
  String get errorInvalidWord;

  /// No description provided for @errorInvalidDeckName.
  ///
  /// In zh, this message translates to:
  /// **'卡組名稱不可空白，且不可超過 100 個字。'**
  String get errorInvalidDeckName;

  /// No description provided for @errorInvalidSettings.
  ///
  /// In zh, this message translates to:
  /// **'設定值超出允許範圍。'**
  String get errorInvalidSettings;

  /// No description provided for @errorUnexpected.
  ///
  /// In zh, this message translates to:
  /// **'發生未預期的錯誤，請稍後再試。'**
  String get errorUnexpected;

  /// No description provided for @actionCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In zh, this message translates to:
  /// **'儲存'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In zh, this message translates to:
  /// **'刪除'**
  String get actionDelete;

  /// No description provided for @actionRetry.
  ///
  /// In zh, this message translates to:
  /// **'重試'**
  String get actionRetry;

  /// No description provided for @actionDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get actionDone;

  /// No description provided for @navBattle.
  ///
  /// In zh, this message translates to:
  /// **'戰鬥'**
  String get navBattle;

  /// No description provided for @navCollection.
  ///
  /// In zh, this message translates to:
  /// **'圖鑑'**
  String get navCollection;

  /// No description provided for @navProgress.
  ///
  /// In zh, this message translates to:
  /// **'進度'**
  String get navProgress;

  /// No description provided for @battleLobbyTitle.
  ///
  /// In zh, this message translates to:
  /// **'選擇戰場'**
  String get battleLobbyTitle;

  /// No description provided for @battleLobbyHint.
  ///
  /// In zh, this message translates to:
  /// **'用學過的單字和怪獸戰鬥。答對攻擊怪獸，答錯會受傷。'**
  String get battleLobbyHint;

  /// No description provided for @battleDeckReady.
  ///
  /// In zh, this message translates to:
  /// **'已學過 {count} 張，可以出戰'**
  String battleDeckReady(int count);

  /// No description provided for @battleDeckNotReady.
  ///
  /// In zh, this message translates to:
  /// **'至少需要 {min} 張已學過的卡片（目前 {count} 張）'**
  String battleDeckNotReady(int min, int count);

  /// No description provided for @battleNoDecks.
  ///
  /// In zh, this message translates to:
  /// **'還沒有卡組。先到「卡組」新增或匯入單字吧！'**
  String get battleNoDecks;

  /// No description provided for @battleTitle.
  ///
  /// In zh, this message translates to:
  /// **'怪獸戰鬥'**
  String get battleTitle;

  /// No description provided for @battleQuestionProgress.
  ///
  /// In zh, this message translates to:
  /// **'第 {current} / {total} 題'**
  String battleQuestionProgress(int current, int total);

  /// No description provided for @battlePromptEnToZh.
  ///
  /// In zh, this message translates to:
  /// **'選出正確的中文意思'**
  String get battlePromptEnToZh;

  /// No description provided for @battlePromptZhToEn.
  ///
  /// In zh, this message translates to:
  /// **'選出正確的英文單字'**
  String get battlePromptZhToEn;

  /// No description provided for @battleYourHp.
  ///
  /// In zh, this message translates to:
  /// **'你的生命'**
  String get battleYourHp;

  /// No description provided for @battleEnemyHp.
  ///
  /// In zh, this message translates to:
  /// **'{name} 的生命'**
  String battleEnemyHp(String name);

  /// No description provided for @battleCorrect.
  ///
  /// In zh, this message translates to:
  /// **'答對了！造成傷害！'**
  String get battleCorrect;

  /// No description provided for @battleWrong.
  ///
  /// In zh, this message translates to:
  /// **'答錯了，受到攻擊！'**
  String get battleWrong;

  /// No description provided for @battleNext.
  ///
  /// In zh, this message translates to:
  /// **'下一題'**
  String get battleNext;

  /// No description provided for @battleSeeResult.
  ///
  /// In zh, this message translates to:
  /// **'查看結果'**
  String get battleSeeResult;

  /// No description provided for @battleWon.
  ///
  /// In zh, this message translates to:
  /// **'勝利！'**
  String get battleWon;

  /// No description provided for @battleLost.
  ///
  /// In zh, this message translates to:
  /// **'落敗……'**
  String get battleLost;

  /// No description provided for @battleEscaped.
  ///
  /// In zh, this message translates to:
  /// **'怪獸逃走了'**
  String get battleEscaped;

  /// No description provided for @battleCaptured.
  ///
  /// In zh, this message translates to:
  /// **'收服了「{name}」！'**
  String battleCaptured(String name);

  /// No description provided for @battleMonsterGrew.
  ///
  /// In zh, this message translates to:
  /// **'「{name}」獲得了經驗值！'**
  String battleMonsterGrew(String name);

  /// No description provided for @battleScore.
  ///
  /// In zh, this message translates to:
  /// **'答對 {correct} / {total} 題'**
  String battleScore(int correct, int total);

  /// No description provided for @battleAgain.
  ///
  /// In zh, this message translates to:
  /// **'再戰一場'**
  String get battleAgain;

  /// No description provided for @battleLeave.
  ///
  /// In zh, this message translates to:
  /// **'離開'**
  String get battleLeave;

  /// No description provided for @errorNotEnoughCards.
  ///
  /// In zh, this message translates to:
  /// **'這個卡組已學過的卡片不足，無法開始戰鬥。'**
  String get errorNotEnoughCards;

  /// No description provided for @collectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'怪獸圖鑑'**
  String get collectionTitle;

  /// No description provided for @collectionProgress.
  ///
  /// In zh, this message translates to:
  /// **'已收服 {owned} / {total}'**
  String collectionProgress(int owned, int total);

  /// No description provided for @collectionUnknown.
  ///
  /// In zh, this message translates to:
  /// **'？？？'**
  String get collectionUnknown;

  /// No description provided for @collectionLevel.
  ///
  /// In zh, this message translates to:
  /// **'Lv {level}'**
  String collectionLevel(int level);

  /// No description provided for @rarityCommon.
  ///
  /// In zh, this message translates to:
  /// **'普通'**
  String get rarityCommon;

  /// No description provided for @rarityRare.
  ///
  /// In zh, this message translates to:
  /// **'稀有'**
  String get rarityRare;

  /// No description provided for @rarityEpic.
  ///
  /// In zh, this message translates to:
  /// **'史詩'**
  String get rarityEpic;

  /// No description provided for @progressTitle.
  ///
  /// In zh, this message translates to:
  /// **'學習進度'**
  String get progressTitle;

  /// No description provided for @progressLevel.
  ///
  /// In zh, this message translates to:
  /// **'等級'**
  String get progressLevel;

  /// No description provided for @progressTotalExp.
  ///
  /// In zh, this message translates to:
  /// **'總經驗值'**
  String get progressTotalExp;

  /// No description provided for @progressStreak.
  ///
  /// In zh, this message translates to:
  /// **'連續天數'**
  String get progressStreak;

  /// No description provided for @progressLongestStreak.
  ///
  /// In zh, this message translates to:
  /// **'最長紀錄'**
  String get progressLongestStreak;

  /// No description provided for @progressMastery.
  ///
  /// In zh, this message translates to:
  /// **'熟練度分佈'**
  String get progressMastery;

  /// No description provided for @progressMasteryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'還沒有卡片'**
  String get progressMasteryEmpty;

  /// No description provided for @masteryNew.
  ///
  /// In zh, this message translates to:
  /// **'新卡'**
  String get masteryNew;

  /// No description provided for @masteryLearning.
  ///
  /// In zh, this message translates to:
  /// **'學習中'**
  String get masteryLearning;

  /// No description provided for @masteryYoung.
  ///
  /// In zh, this message translates to:
  /// **'初步熟悉'**
  String get masteryYoung;

  /// No description provided for @masteryMature.
  ///
  /// In zh, this message translates to:
  /// **'已熟練'**
  String get masteryMature;

  /// No description provided for @progressLegendItem.
  ///
  /// In zh, this message translates to:
  /// **'{label} {count} 張（{percent}%）'**
  String progressLegendItem(String label, int count, int percent);

  /// No description provided for @progressRange.
  ///
  /// In zh, this message translates to:
  /// **'圖表範圍'**
  String get progressRange;

  /// No description provided for @progressRangeWeek.
  ///
  /// In zh, this message translates to:
  /// **'週'**
  String get progressRangeWeek;

  /// No description provided for @progressRangeMonth.
  ///
  /// In zh, this message translates to:
  /// **'月'**
  String get progressRangeMonth;

  /// No description provided for @progressForecast.
  ///
  /// In zh, this message translates to:
  /// **'未來 {days} 天到期'**
  String progressForecast(int days);

  /// No description provided for @progressHistory.
  ///
  /// In zh, this message translates to:
  /// **'近 {days} 天作答'**
  String progressHistory(int days);

  /// No description provided for @progressBarTooltip.
  ///
  /// In zh, this message translates to:
  /// **'{date}：{count} 張'**
  String progressBarTooltip(String date, int count);

  /// No description provided for @progressChartMax.
  ///
  /// In zh, this message translates to:
  /// **'最多 {count}'**
  String progressChartMax(int count);

  /// No description provided for @progressShowTable.
  ///
  /// In zh, this message translates to:
  /// **'數據表'**
  String get progressShowTable;

  /// No description provided for @progressColumnDate.
  ///
  /// In zh, this message translates to:
  /// **'日期'**
  String get progressColumnDate;

  /// No description provided for @progressColumnCount.
  ///
  /// In zh, this message translates to:
  /// **'張數'**
  String get progressColumnCount;

  /// No description provided for @settingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'設定'**
  String get settingsTitle;

  /// No description provided for @settingsStudy.
  ///
  /// In zh, this message translates to:
  /// **'學習'**
  String get settingsStudy;

  /// No description provided for @settingsDailyNewLimit.
  ///
  /// In zh, this message translates to:
  /// **'每日新卡上限'**
  String get settingsDailyNewLimit;

  /// No description provided for @settingsCardsValue.
  ///
  /// In zh, this message translates to:
  /// **'{count} 張'**
  String settingsCardsValue(int count);

  /// No description provided for @settingsRetention.
  ///
  /// In zh, this message translates to:
  /// **'目標記憶率'**
  String get settingsRetention;

  /// No description provided for @settingsRetentionHint.
  ///
  /// In zh, this message translates to:
  /// **'越高，複習越頻繁'**
  String get settingsRetentionHint;

  /// No description provided for @settingsPercentValue.
  ///
  /// In zh, this message translates to:
  /// **'{percent}%'**
  String settingsPercentValue(int percent);

  /// No description provided for @settingsWeakWindow.
  ///
  /// In zh, this message translates to:
  /// **'弱點判斷：最近作答次數'**
  String get settingsWeakWindow;

  /// No description provided for @settingsTimesValue.
  ///
  /// In zh, this message translates to:
  /// **'{count} 次'**
  String settingsTimesValue(int count);

  /// No description provided for @settingsWeakThreshold.
  ///
  /// In zh, this message translates to:
  /// **'弱點判斷：錯誤率門檻'**
  String get settingsWeakThreshold;

  /// No description provided for @settingsReminder.
  ///
  /// In zh, this message translates to:
  /// **'每日複習提醒'**
  String get settingsReminder;

  /// No description provided for @settingsReminderTime.
  ///
  /// In zh, this message translates to:
  /// **'提醒時間'**
  String get settingsReminderTime;

  /// No description provided for @settingsReminderUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'這個平台不支援定時提醒'**
  String get settingsReminderUnsupported;

  /// No description provided for @settingsReminderDenied.
  ///
  /// In zh, this message translates to:
  /// **'沒有取得通知權限，提醒已關閉'**
  String get settingsReminderDenied;

  /// No description provided for @settingsSaved.
  ///
  /// In zh, this message translates to:
  /// **'設定已儲存'**
  String get settingsSaved;

  /// No description provided for @reminderTitle.
  ///
  /// In zh, this message translates to:
  /// **'WordMonster'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In zh, this message translates to:
  /// **'今天的單字在等你，來複習吧！'**
  String get reminderBody;

  /// No description provided for @deckBrowse.
  ///
  /// In zh, this message translates to:
  /// **'瀏覽卡片'**
  String get deckBrowse;

  /// No description provided for @cardsSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜尋單字'**
  String get cardsSearch;

  /// No description provided for @cardsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'沒有符合的卡片'**
  String get cardsEmpty;

  /// No description provided for @cardsReadOnly.
  ///
  /// In zh, this message translates to:
  /// **'內建卡組只能瀏覽，不能修改'**
  String get cardsReadOnly;

  /// No description provided for @cardEdit.
  ///
  /// In zh, this message translates to:
  /// **'編輯單字'**
  String get cardEdit;

  /// No description provided for @cardDelete.
  ///
  /// In zh, this message translates to:
  /// **'刪除卡片'**
  String get cardDelete;

  /// No description provided for @cardDeleteConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'刪除「{word}」？'**
  String cardDeleteConfirmTitle(String word);

  /// No description provided for @cardDeleteConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'這張卡片的學習紀錄會一併刪除，且無法復原。'**
  String get cardDeleteConfirmBody;

  /// No description provided for @pronounce.
  ///
  /// In zh, this message translates to:
  /// **'發音'**
  String get pronounce;

  /// No description provided for @pronounceUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'這張卡片沒有錄音，而且這台裝置不支援語音合成。'**
  String get pronounceUnavailable;

  /// No description provided for @pronounceExample.
  ///
  /// In zh, this message translates to:
  /// **'朗讀例句'**
  String get pronounceExample;

  /// No description provided for @pronounceExampleUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'這台裝置不支援語音合成，無法朗讀例句。'**
  String get pronounceExampleUnavailable;

  /// No description provided for @importTarget.
  ///
  /// In zh, this message translates to:
  /// **'匯入到'**
  String get importTarget;

  /// No description provided for @importTargetNew.
  ///
  /// In zh, this message translates to:
  /// **'新卡組'**
  String get importTargetNew;

  /// No description provided for @importDuplicatesHint.
  ///
  /// In zh, this message translates to:
  /// **'匯入到既有卡組時，已存在的單字會依此設定處理'**
  String get importDuplicatesHint;

  /// No description provided for @backupSection.
  ///
  /// In zh, this message translates to:
  /// **'資料備份'**
  String get backupSection;

  /// No description provided for @backupWarning.
  ///
  /// In zh, this message translates to:
  /// **'備份檔沒有加密，內含你的卡組與學習紀錄，請妥善保管。'**
  String get backupWarning;

  /// No description provided for @backupExport.
  ///
  /// In zh, this message translates to:
  /// **'匯出備份'**
  String get backupExport;

  /// No description provided for @backupRestore.
  ///
  /// In zh, this message translates to:
  /// **'從備份還原'**
  String get backupRestore;

  /// No description provided for @backupWorking.
  ///
  /// In zh, this message translates to:
  /// **'處理中…'**
  String get backupWorking;

  /// No description provided for @backupRestoreConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'從備份還原？'**
  String get backupRestoreConfirmTitle;

  /// No description provided for @backupRestoreConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'這台裝置上目前所有的卡組、學習紀錄、怪獸收藏與設定都會被備份內容取代，且無法復原。'**
  String get backupRestoreConfirmBody;

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In zh, this message translates to:
  /// **'還原'**
  String get backupRestoreConfirm;

  /// No description provided for @backupExported.
  ///
  /// In zh, this message translates to:
  /// **'已匯出 {decks} 個卡組、{cards} 張卡片'**
  String backupExported(int decks, int cards);

  /// No description provided for @backupRestored.
  ///
  /// In zh, this message translates to:
  /// **'已還原 {decks} 個卡組、{cards} 張卡片'**
  String backupRestored(int decks, int cards);

  /// No description provided for @errorInvalidBackup.
  ///
  /// In zh, this message translates to:
  /// **'這不是有效的 WordMonster 備份檔。'**
  String get errorInvalidBackup;

  /// No description provided for @errorUnsupportedBackup.
  ///
  /// In zh, this message translates to:
  /// **'這個備份檔來自較新版本的 WordMonster，請先更新 App。'**
  String get errorUnsupportedBackup;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
