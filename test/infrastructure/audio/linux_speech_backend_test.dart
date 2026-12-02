import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/infrastructure/audio/linux_speech_backend.dart';
import 'package:word_monster/infrastructure/audio/pronunciation_player.dart';

final class _FakeAudioBackend implements AudioBackend {
	final List<String> playedPaths = <String>[];

	@override
	Future<void> playFile(String path) async {
		playedPaths.add(path);
	}
}

final class _FakeProcess implements Process {
	final Completer<int> _exit = Completer<int>();
	bool killed = false;

	void complete([int code = 0]) {
		if (!_exit.isCompleted) {
			_exit.complete(code);
		}
	}

	@override
	Future<int> get exitCode => _exit.future;

	@override
	bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
		killed = true;
		complete(0);
		return true;
	}

	@override
	int get pid => 42;

	@override
	Stream<List<int>> get stderr => const Stream<List<int>>.empty();

	@override
	IOSink get stdin => throw UnimplementedError();

	@override
	Stream<List<int>> get stdout => const Stream<List<int>>.empty();
}

void main() {
	group('LinuxSpeechBackend', () {
		test('is unavailable when no speech engine is found on PATH', () {
			final backend = LinuxSpeechBackend(
				audio: _FakeAudioBackend(),
				tempPath: '/tmp',
				resolveExecutable: (_) => null,
			);

			expect(backend.isAvailable, isFalse);
			expect(backend.engine, isNull);
			expect(() => backend.speak('hello'), throwsStateError);
		});

		test('prefers pico2wave over spd-say and espeak-ng', () {
			final backend = LinuxSpeechBackend(
				audio: _FakeAudioBackend(),
				tempPath: '/tmp',
				resolveExecutable: (name) => '/usr/bin/$name',
			);

			expect(backend.isAvailable, isTrue);
			expect(backend.engine, LinuxSpeechEngine.pico2wave);
		});

		test('falls back to spd-say when pico2wave is absent', () {
			final backend = LinuxSpeechBackend(
				audio: _FakeAudioBackend(),
				tempPath: '/tmp',
				resolveExecutable: (name) => name == 'spd-say' || name == 'espeak-ng' ? '/usr/bin/$name' : null,
			);

			expect(backend.engine, LinuxSpeechEngine.spdSay);
		});

		test('pico2wave synthesizes alternating wav files and plays them via AudioBackend', () async {
			final audio = _FakeAudioBackend();
			final calls = <List<String>>[];
			final backend = LinuxSpeechBackend(
				audio: audio,
				tempPath: '/tmp/wm',
				resolveExecutable: (name) => name == 'pico2wave' ? '/usr/bin/pico2wave' : null,
				runProcess: (exe, args) async {
					calls.add([exe, ...args]);
					return ProcessResult(1, 0, '', '');
				},
			);

			await backend.speak('abandon');
			await backend.speak('abate');

			expect(calls, [
				['/usr/bin/pico2wave', '-l', 'en-US', '-w', '/tmp/wm/word_monster_tts_0.wav', '--', 'abandon'],
				['/usr/bin/pico2wave', '-l', 'en-US', '-w', '/tmp/wm/word_monster_tts_1.wav', '--', 'abate'],
			]);
			expect(audio.playedPaths, [
				'/tmp/wm/word_monster_tts_0.wav',
				'/tmp/wm/word_monster_tts_1.wav',
			]);
		});

		test('spd-say stops prior utterance and speaks with en-US language flag', () async {
			final calls = <List<String>>[];
			final backend = LinuxSpeechBackend(
				audio: _FakeAudioBackend(),
				tempPath: '/tmp',
				resolveExecutable: (name) => name == 'spd-say' ? '/usr/bin/spd-say' : null,
				runProcess: (exe, args) async {
					calls.add([exe, ...args]);
					return ProcessResult(1, 0, '', '');
				},
			);

			await backend.speak('They abandoned the ship.');

			expect(calls, [
				['/usr/bin/spd-say', '-N', 'word_monster', '-S'],
				['/usr/bin/spd-say', '-N', 'word_monster', '-l', 'en-US', '--', 'They abandoned the ship.'],
			]);
		});

		test('espeak-ng interrupts a previous active process before speaking again', () async {
			final started = <_FakeProcess>[];
			final invocations = <List<String>>[];
			final backend = LinuxSpeechBackend(
				audio: _FakeAudioBackend(),
				tempPath: '/tmp',
				resolveExecutable: (name) => name == 'espeak-ng' ? '/usr/bin/espeak-ng' : null,
				startProcess: (exe, args) async {
					invocations.add([exe, ...args]);
					final process = _FakeProcess();
					started.add(process);
					return process;
				},
			);

			await backend.speak('first');
			expect(started.first.killed, isFalse);

			await backend.speak('second');
			expect(started.first.killed, isTrue);
			expect(started.last.killed, isFalse);
			expect(invocations, [
				['/usr/bin/espeak-ng', '-v', 'en-us', '--', 'first'],
				['/usr/bin/espeak-ng', '-v', 'en-us', '--', 'second'],
			]);
		});

		test('throws ProcessException when spd-say fails', () async {
			final backend = LinuxSpeechBackend(
				audio: _FakeAudioBackend(),
				tempPath: '/tmp',
				resolveExecutable: (name) => name == 'spd-say' ? '/usr/bin/spd-say' : null,
				runProcess: (exe, args) async => ProcessResult(1, args.contains('-S') ? 0 : 1, '', 'daemon error'),
			);

			await expectLater(backend.speak('hello'), throwsA(isA<ProcessException>()));
		});
	});
}
