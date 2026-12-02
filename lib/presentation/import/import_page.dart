import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../domain/domain.dart' show DeckId, DuplicatePolicy, ImportError, ImportFailureKind;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../theme/app_theme.dart';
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
		final theme = Theme.of(context);
		final colors = AppColors.of(context);
		final cubit = context.read<ImportCubit>();
		return Scaffold(
			appBar: AppBar(title: Text(l10n.importTitle)),
			body: SafeArea(
				child: BlocBuilder<ImportCubit, ImportState>(
					builder: (context, state) => switch (state) {
						ImportIdle() => Center(
							child: Padding(
								padding: const EdgeInsets.all(24),
								child: ConstrainedBox(
									constraints: const BoxConstraints(maxWidth: 380),
									child: Card(
										child: Padding(
											padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
											child: Column(
												mainAxisSize: MainAxisSize.min,
												crossAxisAlignment: CrossAxisAlignment.stretch,
												children: [
													Center(
														child: Container(
															width: 76,
															height: 76,
															decoration: BoxDecoration(
																color: theme.colorScheme.primaryContainer.withValues(alpha: 0.7),
																shape: BoxShape.circle,
															),
															child: Icon(Icons.file_download_outlined, size: 38, color: theme.colorScheme.primary),
														),
													),
													const SizedBox(height: 20),
													Text(
														l10n.importTitle,
														textAlign: TextAlign.center,
														style: theme.textTheme.titleLarge,
													),
													const SizedBox(height: 8),
													Text(
														'.apkg',
														textAlign: TextAlign.center,
														style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
													),
													const SizedBox(height: 24),
													FilledButton.icon(
														key: const Key('import.pick'),
														icon: const Icon(Icons.folder_open_rounded),
														label: Text(l10n.importPickFile),
														onPressed: cubit.pickAndPreview,
													),
												],
											),
										),
									),
								),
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
								child: ConstrainedBox(
									constraints: const BoxConstraints(maxWidth: 380),
									child: Column(
										mainAxisSize: MainAxisSize.min,
										children: [
											Container(
												width: 64,
												height: 64,
												decoration: BoxDecoration(
													color: colors.dangerContainer,
													shape: BoxShape.circle,
												),
												child: Icon(Icons.error_outline_rounded, size: 32, color: colors.danger),
											),
											const SizedBox(height: 16),
											Text(
												error is InvalidImportPackage ? l10n.importNoUsableNoteType : ErrorMessages.of(l10n, error),
												key: const Key('import.error'),
												textAlign: TextAlign.center,
												style: theme.textTheme.bodyLarge,
											),
											const SizedBox(height: 20),
											OutlinedButton.icon(
												onPressed: cubit.reset,
												icon: const Icon(Icons.refresh_rounded, size: 18),
												label: Text(l10n.actionRetry),
											),
										],
									),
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
			children: [
				const CircularProgressIndicator(),
				const SizedBox(height: 16),
				Text(text, style: Theme.of(context).textTheme.bodyLarge),
			],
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
		final scheme = theme.colorScheme;
		final colors = AppColors.of(context);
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
			padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
			children: [
				// Summary & Note Type
				Card(
					child: Padding(
						padding: const EdgeInsets.all(16),
						child: Column(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								Row(
									children: [
										Container(
											width: 40,
											height: 40,
											decoration: BoxDecoration(
												color: scheme.primaryContainer,
												borderRadius: BorderRadius.circular(12),
											),
											child: Icon(Icons.inventory_2_outlined, color: scheme.onPrimaryContainer, size: 22),
										),
										const SizedBox(width: 12),
										Expanded(
											child: Text(
												l10n.importDeckSummary(state.preview.deckName, state.preview.noteCount),
												key: const Key('import.summary'),
												style: theme.textTheme.titleMedium,
											),
										),
									],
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
							],
						),
					),
				),
				// Live sample preview card (right below summary for immediate verification)
				if (sample?.content case final content?) ...[
					const SizedBox(height: 12),
					Card(
						color: scheme.surfaceContainerLow,
						child: Padding(
							padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
							child: Column(
								crossAxisAlignment: CrossAxisAlignment.start,
								children: [
									Row(
										children: [
											Icon(Icons.visibility_outlined, size: 17, color: scheme.primary),
											const SizedBox(width: 6),
											Text(l10n.importSample, style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary)),
										],
									),
									ListTile(
										key: const Key('import.sample'),
										dense: true,
										contentPadding: EdgeInsets.zero,
										title: Text(content.headword, style: theme.textTheme.titleMedium),
										subtitle: Text(content.meaningZh.split('\n').first, maxLines: 2, overflow: TextOverflow.ellipsis),
										trailing: sample!.audioFileName == null
											? null
											: Container(
												padding: const EdgeInsets.all(8),
												decoration: BoxDecoration(
													color: scheme.primaryContainer,
													shape: BoxShape.circle,
												),
												child: Icon(Icons.volume_up_rounded, size: 18, color: scheme.onPrimaryContainer),
											),
									),
								],
							),
						),
					),
				],
				const SizedBox(height: 12),

				// Field mapping card
				Card(
					child: Padding(
						padding: const EdgeInsets.all(16),
						child: Column(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								Text(l10n.importFieldMapping, style: theme.textTheme.titleMedium),
								const SizedBox(height: 10),
								for (final field in MappedField.values)
									Padding(
										padding: const EdgeInsets.only(bottom: 10),
										child: DropdownButtonFormField<int?>(
											key: Key('import.field.${field.name}'),
											initialValue: state.fields[field],
											isDense: true,
											decoration: InputDecoration(
												labelText: labels[field],
												contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
											),
											items: [
												if (!required.contains(field)) DropdownMenuItem<int?>(child: Text(l10n.importFieldNone)),
												for (var i = 0; i < fieldNames.length; i++)
													DropdownMenuItem<int?>(value: i, child: Text(fieldNames[i])),
											],
											onChanged: (index) => cubit.mapField(field, index),
										),
									),
								if (mapping == null)
									Container(
										padding: const EdgeInsets.all(12),
										decoration: BoxDecoration(
											color: colors.dangerContainer,
											borderRadius: BorderRadius.circular(12),
										),
										child: Row(
											children: [
												Icon(Icons.error_outline_rounded, size: 18, color: colors.onDangerContainer),
												const SizedBox(width: 8),
												Expanded(
													child: Text(l10n.importInvalidMapping, style: TextStyle(color: colors.onDangerContainer, fontSize: 13)),
												),
											],
										),
									),
							],
						),
					),
				),

				const SizedBox(height: 12),

				// Target deck & duplicate policy card
				Card(
					child: Padding(
						padding: const EdgeInsets.all(16),
						child: Column(
							crossAxisAlignment: CrossAxisAlignment.stretch,
							children: [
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
								const SizedBox(height: 2),
								Text(l10n.importDuplicatesHint, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
								const SizedBox(height: 10),
								SegmentedButton<DuplicatePolicy>(
									segments: [
										ButtonSegment(value: DuplicatePolicy.skip, label: Text(l10n.importDuplicateSkip)),
										ButtonSegment(value: DuplicatePolicy.overwrite, label: Text(l10n.importDuplicateOverwrite)),
									],
									selected: {state.duplicatePolicy},
									onSelectionChanged: (selection) => cubit.setDuplicatePolicy(selection.single),
								),
							],
						),
					),
				),

				const SizedBox(height: 20),
				SizedBox(
					height: 54,
					child: FilledButton.icon(
						key: const Key('import.start'),
						onPressed: mapping == null ? null : cubit.startImport,
						icon: const Icon(Icons.file_download_done_rounded),
						label: Text(l10n.importStart),
					),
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
		final colors = AppColors.of(context);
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
				Card(
					child: Padding(
						padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
						child: Column(
							children: [
								Container(
									width: 76,
									height: 76,
									decoration: BoxDecoration(
										color: colors.successContainer,
										shape: BoxShape.circle,
									),
									child: Icon(Icons.check_circle_rounded, size: 42, color: colors.success),
								),
								const SizedBox(height: 16),
								Text(l10n.importDoneTitle, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
								const SizedBox(height: 8),
								Text(
									l10n.importReport(imported, skipped, failed),
									key: const Key('import.report'),
									textAlign: TextAlign.center,
									style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
								),
							],
						),
					),
				),
				if (counts.isNotEmpty) ...[
					const SizedBox(height: 14),
					Card(
						color: colors.warningContainer.withValues(alpha: 0.45),
						child: Padding(
							padding: const EdgeInsets.all(16),
							child: Column(
								crossAxisAlignment: CrossAxisAlignment.start,
								children: [
									Row(
										children: [
											Icon(Icons.info_outline_rounded, size: 18, color: colors.onWarningContainer),
											const SizedBox(width: 8),
											Text(
												l10n.importFailedNotes,
												style: theme.textTheme.titleSmall?.copyWith(color: colors.onWarningContainer),
											),
										],
									),
									const SizedBox(height: 8),
									for (final entry in counts.entries)
										Padding(
											padding: const EdgeInsets.only(top: 4),
											child: Text(
												l10n.importFailCount(label(entry.key), entry.value),
												key: Key('import.fail.${entry.key.name}'),
												style: theme.textTheme.bodyMedium?.copyWith(color: colors.onWarningContainer),
											),
										),
								],
							),
						),
					),
				],
				const SizedBox(height: 24),
				SizedBox(
					height: 52,
					child: FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.actionDone)),
				),
			],
		);
	}
}
