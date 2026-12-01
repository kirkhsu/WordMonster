import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../application/learner/learner_service.dart';
import '../../domain/domain.dart';
import '../../l10n/generated/app_localizations.dart';
import '../backup/backup_section.dart';
import '../common/error_messages.dart';
import '../common/error_reporter.dart';
import '../common/failure_view.dart';

sealed class SettingsState {
	const SettingsState();
}

final class SettingsLoading extends SettingsState {
	const SettingsLoading();
}

/// Settings being edited. [draft] is applied only when saved.
final class SettingsEditing extends SettingsState {
	const SettingsEditing({required this.draft, required this.remindersSupported, this.saving = false});

	final StudySettings draft;
	final bool remindersSupported;
	final bool saving;
}

final class SettingsFailure extends SettingsState {
	const SettingsFailure(this.error);

	final Object error;
}

/// View model of the settings screen.
class SettingsCubit extends Cubit<SettingsState> {
	SettingsCubit(this._service) : super(const SettingsLoading());

	final LearnerService _service;

	Future<void> load() async {
		try {
			emit(SettingsEditing(draft: await _service.getSettings(), remindersSupported: _service.remindersSupported));
		} catch (error, stackTrace) {
			reportError('SettingsCubit.load', error, stackTrace);
			emit(SettingsFailure(error));
		}
	}

	/// Sliders and pickers only produce valid values, so copyWith cannot throw here.
	void edit(StudySettings Function(StudySettings draft) change) {
		final current = state;
		if (current is SettingsEditing && !current.saving) {
			emit(SettingsEditing(draft: change(current.draft), remindersSupported: current.remindersSupported));
		}
	}

	/// Returns the outcome so the page can explain a disabled reminder.
	Future<SettingsUpdateResult?> save(ReminderText text) async {
		final current = state;
		if (current is! SettingsEditing || current.saving) {
			return null;
		}
		emit(SettingsEditing(draft: current.draft, remindersSupported: current.remindersSupported, saving: true));
		try {
			final result = await _service.updateSettings(current.draft, text: text);
			emit(SettingsEditing(draft: await _service.getSettings(), remindersSupported: current.remindersSupported));
			return result;
		} catch (error, stackTrace) {
			reportError('SettingsCubit.save', error, stackTrace);
			emit(SettingsFailure(error));
			return null;
		}
	}
}

class SettingsPage extends StatelessWidget {
	const SettingsPage({super.key});

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		return BlocProvider(
			create: (_) => SettingsCubit(locator())..load(),
			child: Scaffold(
				appBar: AppBar(title: Text(l10n.settingsTitle)),
				body: BlocBuilder<SettingsCubit, SettingsState>(
					builder: (context, state) => switch (state) {
						SettingsLoading() => const Center(child: CircularProgressIndicator()),
						SettingsFailure(:final error) => FailureView(
							message: ErrorMessages.of(l10n, error),
							onRetry: context.read<SettingsCubit>().load,
						),
						SettingsEditing() => _SettingsForm(state: state),
					},
				),
			),
		);
	}
}

class _SettingsForm extends StatelessWidget {
	const _SettingsForm({required this.state});

	final SettingsEditing state;

	Future<void> _save(BuildContext context) async {
		final l10n = AppLocalizations.of(context);
		final messenger = ScaffoldMessenger.of(context);
		final result = await context.read<SettingsCubit>().save(ReminderText(title: l10n.reminderTitle, body: l10n.reminderBody));
		final message = switch (result) {
			SettingsUpdateResult.saved => l10n.settingsSaved,
			SettingsUpdateResult.reminderPermissionDenied => l10n.settingsReminderDenied,
			SettingsUpdateResult.reminderUnsupported => l10n.settingsReminderUnsupported,
			null => null,
		};
		if (message != null) {
			messenger.showSnackBar(SnackBar(content: Text(message)));
		}
	}

	Future<void> _pickTime(BuildContext context) async {
		final cubit = context.read<SettingsCubit>();
		final current = state.draft.reminderTime;
		final picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: current.hour, minute: current.minute));
		if (picked != null) {
			cubit.edit((d) => d.copyWith(reminderTime: ReminderTime(hour: picked.hour, minute: picked.minute)));
		}
	}

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final cubit = context.read<SettingsCubit>();
		final d = state.draft;
		final time = '${d.reminderTime.hour.toString().padLeft(2, '0')}:${d.reminderTime.minute.toString().padLeft(2, '0')}';

		Widget slider({
			required Key key,
			required String label,
			required String value,
			required double current,
			required double min,
			required double max,
			required int divisions,
			required ValueChanged<double> onChanged,
			String? hint,
		}) =>
			Padding(
				padding: const EdgeInsets.only(top: 12),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [
						Row(children: [Expanded(child: Text(label)), Text(value, style: theme.textTheme.titleSmall)]),
						if (hint != null) Text(hint, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
						Slider(key: key, value: current, min: min, max: max, divisions: divisions, label: value, onChanged: onChanged),
					],
				),
			);

		return ListView(
			padding: const EdgeInsets.all(16),
			children: [
				Text(l10n.settingsStudy, style: theme.textTheme.titleMedium),
				slider(
					key: const Key('settings.newLimit'),
					label: l10n.settingsDailyNewLimit,
					value: l10n.settingsCardsValue(d.dailyNewLimit),
					current: d.dailyNewLimit.toDouble().clamp(0, 100),
					min: 0,
					max: 100,
					divisions: 20,
					onChanged: (v) => cubit.edit((s) => s.copyWith(dailyNewLimit: v.round())),
				),
				slider(
					key: const Key('settings.retention'),
					label: l10n.settingsRetention,
					hint: l10n.settingsRetentionHint,
					value: l10n.settingsPercentValue((d.desiredRetention * 100).round()),
					current: d.desiredRetention,
					min: Scheduler.minDesiredRetention,
					max: Scheduler.maxDesiredRetention,
					divisions: 27,
					// Round to whole percents so float steps stay inside the valid range.
					onChanged: (v) => cubit.edit((s) => s.copyWith(desiredRetention: (v * 100).round() / 100)),
				),
				slider(
					key: const Key('settings.weakWindow'),
					label: l10n.settingsWeakWindow,
					value: l10n.settingsTimesValue(d.weakWindowSize),
					current: d.weakWindowSize.toDouble().clamp(3, 20),
					min: 3,
					max: 20,
					divisions: 17,
					onChanged: (v) => cubit.edit((s) => s.copyWith(weakWindowSize: v.round())),
				),
				slider(
					key: const Key('settings.weakThreshold'),
					label: l10n.settingsWeakThreshold,
					value: l10n.settingsPercentValue((d.weakThreshold * 100).round()),
					current: d.weakThreshold.clamp(0.1, 1),
					min: 0.1,
					max: 1,
					divisions: 9,
					onChanged: (v) => cubit.edit((s) => s.copyWith(weakThreshold: (v * 10).round() / 10)),
				),
				const Divider(height: 32),
				SwitchListTile(
					key: const Key('settings.reminder'),
					contentPadding: EdgeInsets.zero,
					title: Text(l10n.settingsReminder),
					subtitle: state.remindersSupported ? null : Text(l10n.settingsReminderUnsupported),
					value: d.reminderEnabled,
					onChanged: state.remindersSupported ? (v) => cubit.edit((s) => s.copyWith(reminderEnabled: v)) : null,
				),
				ListTile(
					key: const Key('settings.reminderTime'),
					contentPadding: EdgeInsets.zero,
					enabled: state.remindersSupported && d.reminderEnabled,
					title: Text(l10n.settingsReminderTime),
					// ListTile greys its title when disabled but not a custom trailing widget.
					trailing: Text(
						time,
						style: theme.textTheme.titleMedium?.copyWith(
							color: state.remindersSupported && d.reminderEnabled ? null : theme.disabledColor,
						),
					),
					onTap: () => _pickTime(context),
				),
				const SizedBox(height: 24),
				FilledButton(
					key: const Key('settings.save'),
					onPressed: state.saving ? null : () => _save(context),
					child: Text(l10n.actionSave),
				),
				const Divider(height: 48),
				// A restore replaces the settings too, so reload the form afterwards.
				BackupSection(onRestored: cubit.load),
			],
		);
	}
}
