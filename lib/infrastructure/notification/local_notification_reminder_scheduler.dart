import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../application/ports/reminder_scheduler.dart';
import '../../domain/domain.dart';

/// [ReminderScheduler] on `flutter_local_notifications` (FR-13).
///
/// Uses inexact daily scheduling on Android, which needs no exact-alarm
/// permission; a few minutes of drift is fine for a study reminder.
/// Linux has no scheduled notifications in the plugin, so [isSupported] is
/// false there.
final class LocalNotificationReminderScheduler implements ReminderScheduler {
	LocalNotificationReminderScheduler([FlutterLocalNotificationsPlugin? plugin])
		: _plugin = plugin ?? FlutterLocalNotificationsPlugin();

	static const int reminderId = 1001;
	static const String _channelId = 'daily_review';
	static const String _channelName = 'Daily review';

	final FlutterLocalNotificationsPlugin _plugin;
	bool _initialized = false;

	@override
	bool get isSupported => Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

	/// Loads time zone data and initializes the plugin; safe to call repeatedly.
	Future<void> _ensureInitialized() async {
		if (_initialized) {
			return;
		}
		tz_data.initializeTimeZones();
		final zone = await FlutterTimezone.getLocalTimezone();
		tz.setLocalLocation(tz.getLocation(zone.identifier));
		const darwin = DarwinInitializationSettings(
			requestAlertPermission: false,
			requestBadgePermission: false,
			requestSoundPermission: false,
		);
		await _plugin.initialize(
			settings: const InitializationSettings(
				android: AndroidInitializationSettings('@mipmap/ic_launcher'),
				iOS: darwin,
				macOS: darwin,
			),
		);
		_initialized = true;
	}

	@override
	Future<bool> requestPermission() async {
		if (!isSupported) {
			return false;
		}
		await _ensureInitialized();
		if (Platform.isAndroid) {
			return await _plugin
					.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
					?.requestNotificationsPermission() ??
				false;
		}
		if (Platform.isIOS) {
			return await _plugin
					.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
					?.requestPermissions(alert: true, badge: true, sound: true) ??
				false;
		}
		return await _plugin
				.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()
				?.requestPermissions(alert: true, badge: true, sound: true) ??
			false;
	}

	@override
	Future<void> scheduleDaily(ReminderTime time, {required String title, required String body}) async {
		if (!isSupported) {
			return;
		}
		await _ensureInitialized();
		await _plugin.cancel(id: reminderId);
		await _plugin.zonedSchedule(
			id: reminderId,
			title: title,
			body: body,
			scheduledDate: tz.TZDateTime.from(nextOccurrence(DateTime.now(), time), tz.local),
			notificationDetails: const NotificationDetails(
				android: AndroidNotificationDetails(_channelId, _channelName, importance: Importance.defaultImportance),
				iOS: DarwinNotificationDetails(),
				macOS: DarwinNotificationDetails(),
			),
			androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
			matchDateTimeComponents: DateTimeComponents.time,
		);
	}

	@override
	Future<void> cancel() async {
		if (!isSupported) {
			return;
		}
		await _ensureInitialized();
		await _plugin.cancel(id: reminderId);
	}

	/// The next local moment at [time] strictly after [now].
	static DateTime nextOccurrence(DateTime now, ReminderTime time) {
		final today = DateTime(now.year, now.month, now.day, time.hour, time.minute);
		return today.isAfter(now) ? today : DateTime(now.year, now.month, now.day + 1, time.hour, time.minute);
	}
}
