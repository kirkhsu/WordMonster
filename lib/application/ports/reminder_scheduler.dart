import '../../domain/domain.dart';

/// Schedules the daily review reminder (FR-13) with the platform.
abstract interface class ReminderScheduler {
	/// False where the platform cannot schedule notifications (e.g. Linux).
	bool get isSupported;

	/// Asks for notification permission; true when granted.
	Future<bool> requestPermission();

	/// Replaces any existing reminder with one firing every day at [time]
	/// (local time). Texts are localized by the caller.
	Future<void> scheduleDaily(ReminderTime time, {required String title, required String body});

	Future<void> cancel();
}
