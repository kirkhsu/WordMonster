import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../domain/domain.dart' show DeckId, DuplicatePolicy, ImportError, ImportFailureKind;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import 'apkg_file_picker.dart';
import 'import_cubit.dart';

class ImportPage extends StatelessWidget {
	const ImportPage({super.key});

	@override
	Widget build(BuildContext context) {
		return BlocProvider(
			create: (_) => ImportCubit(service: locator(), picker: locator<ApkgFilePicker>(), decks: locator()),
			child: const _ImportView(),
		);
	}
}

class _ImportView extends StatelessWidget {
	const _ImportView();

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final cubit = context.read<ImportCubit>();
		return Scaffold(
			appBar: AppBar(title: Text(l10n.importTitle)),
			body: SafeArea(
				child: BlocBuilder<ImportCubit, ImportState>(
					builder: (context, state) => switch (state) {
						ImportIdle() => Center(
							child: FilledButton.icon(
								key: const Key('import.pick'),
								icon: const Icon(Icons.folder_open),
								label: Text(l10n.importPickFile),
								onPressed: cubit.pickAndPreview,
							),
						),
						ImportLoadingPreview() => _Busy(text: l10n.importReading),
						ImportRunning() => _Busy(text: l10n.importRunning),
						ImportReady() => _ReadyView(state: state),
						ImportFinished(:final report) => _ReportView(
							imported: report.imported,
							skipped: report.skipped,
							failed: report.failed,
							errors: report.errors,
						),
						ImportFailure(:final error) => Center(
							child: Padding(
								padding: const EdgeInsets.all(24),
								child: Column(
									mainAxisSize: MainAxisSize.min,
									children: [
										Text(
											error is InvalidImportPackage ? l10n.importNoUsableNoteType : ErrorMessages.of(l10n, error),
											key: const Key('import.error'),
											textAlign: TextAlign.center,
										),
										const SizedBox(height: 12),
										OutlinedButton(onPressed: cubit.reset, child: Text(l10n.actionRetry)),
									],
								),
							),
						),
					},
				),
			),
		);
	}
}

class _Busy extends StatelessWidget {
	const _Busy({required this.text});

	final String text;

	@override
	Widget build(BuildContext context) => Center(
		child: Column(
			mainAxisSize: MainAxisSize.min,
			children: [const CircularProgressIndicator(), const SizedBox(height: 16), Text(text)],
		),
	);
}

class _ReadyView extends StatelessWidget {
	const _ReadyView({required this.state});

	final ImportReady state;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final cubit = context.read<ImportCubit>();
		final fieldNames = state.noteType.fieldNames;
		final labels = {
			MappedField.headword: l10n.cardHeadword,
			MappedField.meaning: l10n.cardMeaning,
			MappedField.partOfSpeech: l10n.cardPartOfSpeech,
			MappedField.phonetic: l10n.cardPhonetic,
			MappedField.example: l10n.cardExample,
			MappedField.audio: l10n.cardAudio,
		};
		const required = {MappedField.headword, MappedField.meaning};
		final mapping = state.mapping;
		final sample = state.sample;

		return ListView(
			padding: const EdgeInsets.all(16),
			children: [
				Text(
					l10n.importDeckSummary(state.preview.deckName, state.preview.noteCount),
					key: const Key('import.summary'),
					style: theme.textTheme.titleMedium,
				),
				if (state.preview.noteTypes.length > 1) ...[
					const SizedBox(height: 16),
					DropdownButtonFormField<String>(
						initialValue: state.noteType.name,
						decoration: InputDecoration(labelText: l10n.importNoteType),
						items: [
							for (final type in state.preview.noteTypes)
								DropdownMenuItem(value: type.name, child: Text(l10n.importNoteTypeOption(type.name, type.noteCount))),
						],
						onChanged: (name) => name == null ? null : cubit.selectNoteType(name),
					),
				],
				const SizedBox(height: 16),
				Text(l10n.importFieldMapping, style: theme.textTheme.titleSmall),
				for (final field in MappedField.values)
					DropdownButtonFormField<int?>(
						key: Key('import.field.${field.name}'),
						initialValue: state.fields[field],
						decoration: InputDecoration(labelText: labels[field]),
						items: [
							if (!required.contains(field)) DropdownMenuItem<int?>(child: Text(l10n.importFieldNone)),
							for (var i = 0; i < fieldNames.length; i++)
								DropdownMenuItem<int?>(value: i, child: Text(fieldNames[i])),
						],
						onChanged: (index) => cubit.mapField(field, index),
					),
				if (mapping == null) ...[
					const SizedBox(height: 8),
					Text(l10n.importInvalidMapping, style: TextStyle(color: theme.colorScheme.error)),
				],
				if (sample?.content case final content?) ...[
					const SizedBox(height: 16),
					Text(l10n.importSample, style: theme.textTheme.titleSmall),
					ListTile(
						key: const Key('import.sample'),
						title: Text(content.headword),
						subtitle: Text(content.meaningZh.split('\n').first, maxLines: 2, overflow: TextOverflow.ellipsis),
						trailing: sample!.audioFileName == null ? null : const Icon(Icons.volume_up),
					),
				],
				const SizedBox(height: 16),
				DropdownButtonFormField<DeckId?>(
					key: const Key('import.target'),
					initialValue: state.targetDeckId,
					decoration: InputDecoration(labelText: l10n.importTarget),
					items: [
						DropdownMenuItem<DeckId?>(child: Text('${l10n.importTargetNew}（${state.preview.deckName}）')),
						for (final deck in state.targetDecks) DropdownMenuItem<DeckId?>(value: deck.id, child: Text(deck.name)),
					],
					onChanged: cubit.selectTarget,
				),
				const SizedBox(height: 16),
				Text(l10n.importDuplicates, style: theme.textTheme.titleSmall),
				Text(l10n.importDuplicatesHint, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
				const SizedBox(height: 8),
				SegmentedButton<DuplicatePolicy>(
					segments: [
						ButtonSegment(value: DuplicatePolicy.skip, label: Text(l10n.importDuplicateSkip)),
						ButtonSegment(value: DuplicatePolicy.overwrite, label: Text(l10n.importDuplicateOverwrite)),
					],
					selected: {state.duplicatePolicy},
					onSelectionChanged: (selection) => cubit.setDuplicatePolicy(selection.single),
				),
				const SizedBox(height: 24),
				FilledButton(
					key: const Key('import.start'),
					onPressed: mapping == null ? null : cubit.startImport,
					child: Text(l10n.importStart),
				),
			],
		);
	}
}

class _ReportView extends StatelessWidget {
	const _ReportView({required this.imported, required this.skipped, required this.failed, required this.errors});

	final int imported;
	final int skipped;
	final int failed;

	/// Recorded errors (capped); summarized per kind, details stay in logs.
	final List<ImportError> errors;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final counts = <ImportFailureKind, int>{};
		for (final error in errors) {
			counts.update(error.kind, (n) => n + 1, ifAbsent: () => 1);
		}
		String label(ImportFailureKind kind) => switch (kind) {
			ImportFailureKind.unsupportedNoteType => l10n.importFailUnsupportedType,
			ImportFailureKind.missingFields => l10n.importFailMissingFields,
			ImportFailureKind.invalidContent => l10n.importFailInvalidContent,
		};
		return ListView(
			padding: const EdgeInsets.all(24),
			children: [
				const Icon(Icons.check_circle_outline, size: 64),
				const SizedBox(height: 16),
				Text(l10n.importDoneTitle, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
				const SizedBox(height: 8),
				Text(l10n.importReport(imported, skipped, failed), key: const Key('import.report'), textAlign: TextAlign.center),
				if (counts.isNotEmpty) ...[
					const SizedBox(height: 16),
					Text(l10n.importFailedNotes, style: theme.textTheme.titleSmall),
					for (final entry in counts.entries)
						Text(l10n.importFailCount(label(entry.key), entry.value), key: Key('import.fail.${entry.key.name}')),
				],
				const SizedBox(height: 24),
				FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.actionDone)),
			],
		);
	}
}
