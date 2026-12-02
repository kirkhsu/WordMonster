import 'dart:io';

import 'package:path/path.dart' as p;

import 'pronunciation_player.dart';

/// Supported Linux command-line speech engines, ordered from most natural
/// English voice to widest default availability.
enum LinuxSpeechEngine {
	/// `libttspico-utils` (`pico2wave`): natural offline English voice -> WAV.
	pico2wave('pico2wave'),

	/// `speech-dispatcher` (`spd-say`): preinstalled on most Debian/Ubuntu desktops.
	spdSay('spd-say'),

	/// `espeak-ng`: lightweight offline synthesizer.
	espeakNg('espeak-ng'),

	/// Legacy `espeak` fallback.
	espeak('espeak');

	const LinuxSpeechEngine(this.executableName);

	final String executableName;
}

typedef ExecutableResolver = String? Function(String name);
typedef ProcessRunner = Future<ProcessResult> Function(String executable, List<String> arguments);
typedef ProcessStarter = Future<Process> Function(String executable, List<String> arguments);

/// Linux [SpeechBackend] using locally installed CLI speech engines (FR-12).
///
/// Auto-detects the best available engine at construction time:
/// `pico2wave` -> `spd-say` -> `espeak-ng` -> `espeak`.
/// All commands are invoked directly without a shell so arbitrary card text
/// can never cause command injection.
final class LinuxSpeechBackend implements SpeechBackend {
	LinuxSpeechBackend({
		required AudioBackend audio,
		required String tempPath,
		ExecutableResolver? resolveExecutable,
		ProcessRunner? runProcess,
		ProcessStarter? startProcess,
	})	: _audio = audio,
			_tempPath = tempPath,
			_runProcess = runProcess ?? Process.run,
			_startProcess = startProcess ?? Process.start {
		final resolve = resolveExecutable ?? findExecutableOnPath;
		for (final candidate in LinuxSpeechEngine.values) {
			final path = resolve(candidate.executableName);
			if (path != null) {
				_engine = candidate;
				_executable = path;
				break;
			}
		}
	}

	final AudioBackend _audio;
	final String _tempPath;
	final ProcessRunner _runProcess;
	final ProcessStarter _startProcess;

	LinuxSpeechEngine? _engine;
	String? _executable;
	Process? _activeProcess;
	int _wavSlot = 0;

	LinuxSpeechEngine? get engine => _engine;

	@override
	bool get isAvailable => _engine != null && _executable != null;

	@override
	Future<void> speak(String text) async {
		final engine = _engine;
		final executable = _executable;
		if (engine == null || executable == null) {
			throw StateError('No Linux speech engine is available');
		}
		final trimmed = text.trim();
		if (trimmed.isEmpty) {
			return;
		}
		switch (engine) {
			case LinuxSpeechEngine.pico2wave:
				await _speakWithPico(executable, trimmed);
			case LinuxSpeechEngine.spdSay:
				await _speakWithSpdSay(executable, trimmed);
			case LinuxSpeechEngine.espeakNg:
			case LinuxSpeechEngine.espeak:
				await _speakWithEspeak(executable, trimmed);
		}
	}

	Future<void> _speakWithPico(String executable, String text) async {
		// Alternate between two temp files so writing a new utterance never
		// races with the audio backend reading the previous file.
		final wavPath = p.join(_tempPath, 'word_monster_tts_${_wavSlot++ % 2}.wav');
		final result = await _runProcess(executable, ['-l', 'en-US', '-w', wavPath, '--', text]);
		if (result.exitCode != 0) {
			throw ProcessException(executable, ['-l', 'en-US'], '${result.stderr}', result.exitCode);
		}
		await _audio.playFile(wavPath);
	}

	Future<void> _speakWithSpdSay(String executable, String text) async {
		// Stop any previous WordMonster utterance (best effort).
		await _runProcess(executable, ['-N', 'word_monster', '-S']);
		final result = await _runProcess(executable, ['-N', 'word_monster', '-l', 'en-US', '--', text]);
		if (result.exitCode != 0) {
			throw ProcessException(executable, ['-l', 'en-US'], '${result.stderr}', result.exitCode);
		}
	}

	Future<void> _speakWithEspeak(String executable, String text) async {
		_activeProcess?.kill();
		final process = await _startProcess(executable, ['-v', 'en-us', '--', text]);
		_activeProcess = process;
		// Drain streams so the child process never blocks on a full pipe buffer.
		process.stdout.drain<void>().ignore();
		process.stderr.drain<void>().ignore();
		process.exitCode.then((_) {
			if (identical(_activeProcess, process)) {
				_activeProcess = null;
			}
		}).ignore();
	}

	/// Searches PATH (or standard system bin folders) for an executable file.
	static String? findExecutableOnPath(String name) {
		final pathEnv = Platform.environment['PATH'];
		final dirs = (pathEnv == null || pathEnv.isEmpty)
			? const ['/usr/local/bin', '/usr/bin', '/bin']
			: pathEnv.split(':');
		for (final dir in dirs) {
			if (dir.isEmpty) {
				continue;
			}
			final candidate = File(p.join(dir, name));
			if (candidate.existsSync()) {
				final mode = candidate.statSync().mode;
				if ((mode & 0x49) != 0) {
					return candidate.path;
				}
			}
		}
		return null;
	}
}
