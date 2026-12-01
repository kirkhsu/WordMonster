import 'dart:math';

import '../../application/ports/id_generator.dart';

/// 128-bit random hex ids from a CSPRNG (collision probability negligible;
/// no uuid dependency needed).
final class RandomIdGenerator implements IdGenerator {
	RandomIdGenerator({Random? random}) : _random = random ?? Random.secure();

	static const int idLengthBytes = 16;

	final Random _random;

	@override
	String newId() {
		final buffer = StringBuffer();
		for (var i = 0; i < idLengthBytes; i++) {
			buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
		}
		return buffer.toString();
	}
}
