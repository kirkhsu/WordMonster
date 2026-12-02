import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:integration_test/integration_test.dart';
import 'package:word_monster/application/ports/pronunciation_player.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/audio/pronunciation_player.dart';
import 'package:word_monster/infrastructure/media/file_media_store.dart';
import 'package:word_monster/infrastructure/notification/local_notification_reminder_scheduler.dart';
import 'package:word_monster/presentation/backup/backup_file_gateway.dart';

/// Platform adapters on a real Android device / emulator (skipped elsewhere): notifications,
/// text-to-speech, audio playback, share sheet and file picker.
///
/// System UI (permission grant, share sheet, document picker) is driven from
/// the host with adb by tool/android_platform_host.sh, which also takes
/// screenshots while the system UI is open.
///
/// Run: flutter test integration_test/android_platform_test.dart -d <android device>
///      [--dart-define=PICK_BACKUP=<name>]  (same name as the host script's third argument)
/// Backup file name the host puts in Download and picks; empty = cancel.
const String pickBackup = String.fromEnvironment('PICK_BACKUP');

void main() {
	IntegrationTestWidgetsFlutterBinding.ensureInitialized();

	Future<void> waitFor(Future<bool> Function() condition, String what, {Duration timeout = const Duration(seconds: 60)}) async {
		final deadline = DateTime.now().add(timeout);
		while (!await condition()) {
			if (DateTime.now().isAfter(deadline)) {
				fail('Timed out waiting for $what');
			}
			await Future<void>.delayed(const Duration(milliseconds: 500));
		}
	}

	testWidgets('daily reminder: permission, schedule and cancel (FR-13)', skip: !Platform.isAndroid, (tester) async {
		final plugin = FlutterLocalNotificationsPlugin();
		final scheduler = LocalNotificationReminderScheduler(plugin);
		expect(scheduler.isSupported, isTrue);

		// The host grants POST_NOTIFICATIONS with `pm grant` once the app is
		// installed, so requestPermission() returns without a dialog.
		final android = plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()!;
		await waitFor(() async => await android.areNotificationsEnabled() ?? false, 'notification permission from the host');
		expect(await scheduler.requestPermission(), isTrue);

		// Act: schedule, then reschedule (must replace, not add)
		await scheduler.scheduleDaily(ReminderTime(hour: 7, minute: 30), title: 'WordMonster', body: 'first');
		await scheduler.scheduleDaily(ReminderTime(hour: 20, minute: 15), title: 'WordMonster', body: 'Time to review');
		final pending = await plugin.pendingNotificationRequests();

		// Assert
		expect(pending.map((r) => r.id), [LocalNotificationReminderScheduler.reminderId]);
		expect(pending.single.body, 'Time to review');
		// ignore: avoid_print
		print('REMINDER_SCHEDULED:${pending.length}');

		// Act & Assert: cancel
		await scheduler.cancel();
		expect(await plugin.pendingNotificationRequests(), isEmpty);
	});

	testWidgets('text-to-speech reads the headword and the English example (FR-12)', skip: !Platform.isAndroid, (tester) async {
		// Engine and voice data on this device
		final tts = FlutterTts();
		final engines = (await tts.getEngines as List).cast<String>();
		// ignore: avoid_print
		print('TTS_ENGINES:$engines');
		expect(engines, isNotEmpty);
		expect(await tts.isLanguageAvailable('en-US'), isTrue);

		// The engine really synthesizes audio for the text we pass it.
		final out = File('${(await Directory.systemTemp.createTemp('tts_')).path}/example.wav');
		await tts.awaitSynthCompletion(true);
		final synth = await tts.synthesizeToFile('They abandoned the ship.', out.path, true);
		expect(synth, 1);
		await waitFor(() async => out.existsSync() && out.lengthSync() > 1000, 'synthesized audio file', timeout: const Duration(seconds: 20));
		// ignore: avoid_print
		print('TTS_SYNTH_BYTES:${out.lengthSync()}');

		// Act: the production player, without recordings
		final media = FileMediaStore((await Directory.systemTemp.createTemp('media_')).path);
		final player = AudioFirstPronunciationPlayer(media: media, audio: AudioplayersBackend(), speech: FlutterTtsBackend());
		final content = WordContent(headword: 'abandon', meaningZh: '放棄', exampleSentence: 'They abandoned the ship. 他們棄船了。');

		// Assert
		expect(await player.pronounce(content), PronunciationResult.spokeText);
		expect(await player.speakExample(content), PronunciationResult.spokeText);
	});

	testWidgets('imported recordings play through audioplayers (FR-12)', skip: !Platform.isAndroid, (tester) async {
		// Arrange: a 0.3 s 440 Hz WAV file stands in for an imported recording
		final dir = await Directory.systemTemp.createTemp('audio_');
		final file = File('${dir.path}/tone.wav')..writeAsBytesSync(_toneWav());
		final audio = AudioPlayer();
		addTearDown(audio.dispose);
		final completed = audio.onPlayerComplete.first;

		// Act
		await audio.play(DeviceFileSource(file.path));

		// Assert: playback starts and runs to the end
		await completed.timeout(const Duration(seconds: 10));
		// ignore: avoid_print
		print('AUDIO_PLAYED:true');
	});

	testWidgets('backups go out through the share sheet and come back through the picker (FR-14)', skip: !Platform.isAndroid, (tester) async {
		final temp = await Directory.systemTemp.createTemp('backup_');
		final gateway = SystemBackupFileGateway(tempPath: temp.path);

		// Export path: mobile writes to the temp folder, no save dialog
		final path = await gateway.chooseExportPath('wordmonster-test.wmbackup');
		expect(path, startsWith(temp.path));
		File(path!).writeAsBytesSync([0x50, 0x4b, 0x05, 0x06, ...List.filled(18, 0)]);

		// The host takes a screenshot of the share sheet and closes it.
		// ignore: avoid_print
		print('HOST:SHARE_SHEET');
		await gateway.deliver(path).timeout(const Duration(seconds: 60));

		// The host either backs out of the document picker, or (with
		// PICK_BACKUP) picks that file from Download.
		// ignore: avoid_print
		print('HOST:DOCUMENT_PICKER');
		final picked = await gateway.pickBackupFile().timeout(const Duration(seconds: 60));
		if (pickBackup.isEmpty) {
			expect(picked, isNull, reason: 'the picker was cancelled');
		} else {
			// The picked document is readable from the returned path.
			expect(picked, isNotNull);
			expect(File(picked!).readAsBytesSync().take(4), [0x50, 0x4b, 0x05, 0x06]);
			// ignore: avoid_print
			print('PICKED:${picked.split('/').last}');
		}
	});
}

/// 16-bit mono PCM WAV with a short sine tone.
Uint8List _toneWav() {
	const sampleRate = 16000;
	const samples = sampleRate * 3 ~/ 10;
	final data = ByteData(44 + samples * 2);
	void ascii(int offset, String text) {
		for (var i = 0; i < text.length; i++) {
			data.setUint8(offset + i, text.codeUnitAt(i));
		}
	}

	ascii(0, 'RIFF');
	data.setUint32(4, 36 + samples * 2, Endian.little);
	ascii(8, 'WAVE');
	ascii(12, 'fmt ');
	data.setUint32(16, 16, Endian.little);
	data.setUint16(20, 1, Endian.little);
	data.setUint16(22, 1, Endian.little);
	data.setUint32(24, sampleRate, Endian.little);
	data.setUint32(28, sampleRate * 2, Endian.little);
	data.setUint16(32, 2, Endian.little);
	data.setUint16(34, 16, Endian.little);
	ascii(36, 'data');
	data.setUint32(40, samples * 2, Endian.little);
	for (var i = 0; i < samples; i++) {
		final value = (math.sin(2 * math.pi * 440 * i / sampleRate) * 8000).round();
		data.setInt16(44 + i * 2, value, Endian.little);
	}
	return data.buffer.asUint8List();
}
