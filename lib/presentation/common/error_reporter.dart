import 'package:logging/logging.dart';

import '../../application/ports/infrastructure_exception.dart';
import '../../domain/domain.dart';

final Logger _log = Logger('WordMonster');

/// Records an error caught at a UI boundary (cubit / bloc) in English.
///
/// Privacy: only messages of the app's own exception types are logged, as
/// they never contain learner content. Any other error is logged by type
/// name only, because platform messages can include file paths (with the
/// OS user name) or other data the app does not control.
void reportError(String context, Object error, StackTrace stackTrace) {
	_log.severe('$context failed: ${describeError(error)}', null, stackTrace);
}

/// Privacy-safe one-line description of [error].
String describeError(Object error) => switch (error) {
	DomainException(:final message) => '${error.runtimeType}: $message',
	InfrastructureException(:final message) => '${error.runtimeType}: $message',
	_ => '${error.runtimeType}',
};
