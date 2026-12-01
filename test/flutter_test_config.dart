import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

/// Global test setup picked up automatically by `flutter test`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
	// Each test intentionally opens its own AppDatabase instance.
	driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
	// A tap that misses its widget (e.g. off screen) must fail the test
	// instead of printing a warning and passing by luck.
	WidgetController.hitTestWarningShouldBeFatal = true;
	await testMain();
}
