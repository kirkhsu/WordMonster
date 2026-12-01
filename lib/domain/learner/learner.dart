import 'study_settings.dart';

extension type const LearnerId(String value) {}

/// The single learner of this device (E-01).
final class Learner {
	Learner({
		required this.id,
		required String displayName,
		required StudySettings settings,
	})  : _displayName = displayName,
			_settings = settings;

	/// The learner created on first launch.
	factory Learner.createDefault() => Learner(
		id: defaultId,
		displayName: 'Learner',
		settings: StudySettings.defaults(),
	);

	static const LearnerId defaultId = LearnerId('default');

	final LearnerId id;
	String _displayName;
	StudySettings _settings;

	String get displayName => _displayName;
	StudySettings get settings => _settings;

	void rename(String displayName) {
		final trimmed = displayName.trim();
		if (trimmed.isEmpty || trimmed.length > 50) {
			throw ArgumentError.value(displayName, 'displayName', 'must be 1-50 characters');
		}
		_displayName = trimmed;
	}

	void updateSettings(StudySettings settings) {
		_settings = settings;
	}
}
