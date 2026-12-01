import 'package:file_selector/file_selector.dart';

/// Lets the learner choose an `.apkg` file. Abstracted so widget tests can
/// supply a path without the platform dialog.
abstract interface class ApkgFilePicker {
	/// Returns the selected file path, or null when cancelled.
	Future<String?> pickApkg();
}

final class SystemApkgFilePicker implements ApkgFilePicker {
	const SystemApkgFilePicker();

	/// `.apkg` has no registered MIME type / UTI, so mobile pickers fall back
	/// to generic types; the reader validates the content anyway.
	static const XTypeGroup _anki = XTypeGroup(
		label: 'Anki',
		extensions: ['apkg'],
		mimeTypes: ['application/zip', 'application/octet-stream', 'application/apkg'],
		uniformTypeIdentifiers: ['public.data'],
	);

	@override
	Future<String?> pickApkg() async => (await openFile(acceptedTypeGroups: const [_anki]))?.path;
}
