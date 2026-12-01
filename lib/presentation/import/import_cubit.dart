import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/deck/deck_service.dart';
import '../../application/import/anki_note_mapper.dart';
import '../../application/import/field_mapping.dart';
import '../../application/import/import_deck_service.dart';
import '../../application/ports/anki_package_reader.dart';
import '../../domain/domain.dart';
import '../common/error_reporter.dart';
import 'apkg_file_picker.dart';

/// WordContent properties the learner can map Anki fields to (Q-H).
enum MappedField { headword, meaning, partOfSpeech, phonetic, example, audio }

sealed class ImportState {
	const ImportState();
}

final class ImportIdle extends ImportState {
	const ImportIdle();
}

final class ImportLoadingPreview extends ImportState {
	const ImportLoadingPreview();
}

/// Preview loaded; the learner reviews the note type, mapping and options.
final class ImportReady extends ImportState {
	const ImportReady({
		required this.filePath,
		required this.preview,
		required this.noteType,
		required this.fields,
		required this.duplicatePolicy,
		this.targetDecks = const [],
		this.targetDeckId,
	});

	final String filePath;
	final ImportPreview preview;
	final AnkiNoteType noteType;
	final Map<MappedField, int?> fields;
	final DuplicatePolicy duplicatePolicy;

	/// Existing decks the package can be imported into (editable ones only).
	final List<Deck> targetDecks;

	/// Null imports into a new deck named after the package.
	final DeckId? targetDeckId;

	/// Null while the mapping is incomplete or maps a field twice.
	FieldMapping? get mapping {
		final headword = fields[MappedField.headword];
		final meaning = fields[MappedField.meaning];
		if (headword == null || meaning == null) {
			return null;
		}
		try {
			return FieldMapping(
				noteTypeName: noteType.name,
				headwordIndex: headword,
				meaningIndex: meaning,
				partOfSpeechIndex: fields[MappedField.partOfSpeech],
				phoneticIndex: fields[MappedField.phonetic],
				exampleIndex: fields[MappedField.example],
				audioIndex: fields[MappedField.audio],
			);
		} on ArgumentError {
			return null;
		}
	}

	/// The first sample note of the selected type, mapped with [mapping].
	NoteMappingResult? get sample {
		final current = mapping;
		final note = preview.samples.where((n) => n.noteTypeName == noteType.name).firstOrNull;
		return current == null || note == null ? null : const AnkiNoteMapper().map(note, current);
	}

	ImportReady copyWith({
		AnkiNoteType? noteType,
		Map<MappedField, int?>? fields,
		DuplicatePolicy? duplicatePolicy,
		DeckId? Function()? targetDeckId,
	}) =>
		ImportReady(
			filePath: filePath,
			preview: preview,
			noteType: noteType ?? this.noteType,
			fields: fields ?? this.fields,
			duplicatePolicy: duplicatePolicy ?? this.duplicatePolicy,
			targetDecks: targetDecks,
			targetDeckId: targetDeckId == null ? this.targetDeckId : targetDeckId(),
		);
}

final class ImportRunning extends ImportState {
	const ImportRunning();
}

final class ImportFinished extends ImportState {
	const ImportFinished(this.report);

	final ImportReport report;
}

final class ImportFailure extends ImportState {
	const ImportFailure(this.error);

	final Object error;
}

/// Import wizard (US-01): pick file -> preview & mapping -> import -> report.
class ImportCubit extends Cubit<ImportState> {
	ImportCubit({required ImportDeckService service, required ApkgFilePicker picker, required DeckService decks})
		: _service = service,
			_picker = picker,
			_decks = decks,
			super(const ImportIdle());

	final ImportDeckService _service;
	final ApkgFilePicker _picker;
	final DeckService _decks;

	Future<void> pickAndPreview() async {
		final path = await _picker.pickApkg();
		if (path == null) {
			return;
		}
		emit(const ImportLoadingPreview());
		try {
			final preview = await _service.previewApkg(path);
			if (preview.noteTypes.isEmpty) {
				emit(const ImportFailure(InvalidImportPackage()));
				return;
			}
			final noteType = preview.noteTypes.first;
			final targets = (await _decks.listDecks()).where((deck) => deck.isContentEditable).toList();
			emit(ImportReady(
				filePath: path,
				preview: preview,
				noteType: noteType,
				fields: _fieldsOf(FieldMapping.suggestFrom(noteType.name, noteType.fieldNames)),
				duplicatePolicy: DuplicatePolicy.skip,
				targetDecks: targets,
			));
		} catch (error, stackTrace) {
			reportError('ImportCubit.pickAndPreview', error, stackTrace);
			emit(ImportFailure(error));
		}
	}

	/// Switching the note type re-suggests the mapping for its fields.
	void selectNoteType(String name) {
		final current = state;
		if (current is! ImportReady) {
			return;
		}
		final noteType = current.preview.noteTypes.firstWhere((type) => type.name == name);
		emit(current.copyWith(
			noteType: noteType,
			fields: _fieldsOf(FieldMapping.suggestFrom(noteType.name, noteType.fieldNames)),
		));
	}

	void mapField(MappedField field, int? fieldIndex) {
		final current = state;
		if (current is ImportReady) {
			emit(current.copyWith(fields: {...current.fields, field: fieldIndex}));
		}
	}

	/// [deckId] null means "new deck".
	void selectTarget(DeckId? deckId) {
		final current = state;
		if (current is ImportReady) {
			emit(current.copyWith(targetDeckId: () => deckId));
		}
	}

	void setDuplicatePolicy(DuplicatePolicy policy) {
		final current = state;
		if (current is ImportReady) {
			emit(current.copyWith(duplicatePolicy: policy));
		}
	}

	Future<void> startImport() async {
		final current = state;
		final mapping = current is ImportReady ? current.mapping : null;
		if (current is! ImportReady || mapping == null) {
			return;
		}
		emit(const ImportRunning());
		try {
			final report = await _service.importApkg(ImportApkgCommand(
				filePath: current.filePath,
				mapping: mapping,
				duplicatePolicy: current.duplicatePolicy,
				targetDeckId: current.targetDeckId,
			));
			emit(ImportFinished(report));
		} catch (error, stackTrace) {
			reportError('ImportCubit.startImport', error, stackTrace);
			emit(ImportFailure(error));
		}
	}

	void reset() => emit(const ImportIdle());

	static Map<MappedField, int?> _fieldsOf(FieldMapping? mapping) => {
		MappedField.headword: mapping?.headwordIndex,
		MappedField.meaning: mapping?.meaningIndex,
		MappedField.partOfSpeech: mapping?.partOfSpeechIndex,
		MappedField.phonetic: mapping?.phoneticIndex,
		MappedField.example: mapping?.exampleIndex,
		MappedField.audio: mapping?.audioIndex,
	};
}

/// The package opened but contains no importable note type.
final class InvalidImportPackage implements Exception {
	const InvalidImportPackage();
}
