import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';

/// Placeholder monster art drawn in code until real sprites exist.
///
/// The look is derived deterministically from the species id (outline
/// waviness, eye count) and rarity (palette, horns), so every species keeps
/// the same face across sessions. [silhouette] hides details of species that
/// have not been captured yet.
class MonsterAvatar extends StatelessWidget {
	const MonsterAvatar({super.key, required this.species, this.size = 120, this.silhouette = false});

	final MonsterSpecies species;
	final double size;
	final bool silhouette;

	@override
	Widget build(BuildContext context) {
		final scheme = Theme.of(context).colorScheme;
		return Semantics(
			label: silhouette ? null : species.name,
			image: true,
			child: SizedBox.square(
				dimension: size,
				child: CustomPaint(
					painter: _MonsterPainter(
						seed: _stableHash(species.id.value),
						palette: silhouette
							? _Palette(body: scheme.onSurface.withValues(alpha: 0.18), accent: scheme.onSurface.withValues(alpha: 0.18))
							: _Palette.of(species.rarity),
						horns: species.rarity == Rarity.epic,
						showFace: !silhouette,
						ink: scheme.surface,
						pupil: const Color(0xFF1C1B1F),
					),
				),
			),
		);
	}

	/// FNV-1a: stable across runs and platforms (String.hashCode is not).
	static int _stableHash(String value) {
		var hash = 0x811c9dc5;
		for (final unit in value.codeUnits) {
			hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
		}
		return hash;
	}
}

final class _Palette {
	const _Palette({required this.body, required this.accent});

	factory _Palette.of(Rarity rarity) => switch (rarity) {
		Rarity.common => const _Palette(body: Color(0xFF4DB6AC), accent: Color(0xFF00796B)),
		Rarity.rare => const _Palette(body: Color(0xFF7986CB), accent: Color(0xFF303F9F)),
		Rarity.epic => const _Palette(body: Color(0xFFFFB74D), accent: Color(0xFFE65100)),
	};

	final Color body;
	final Color accent;
}

class _MonsterPainter extends CustomPainter {
	_MonsterPainter({
		required this.seed,
		required this.palette,
		required this.horns,
		required this.showFace,
		required this.ink,
		required this.pupil,
	});

	final int seed;
	final _Palette palette;
	final bool horns;
	final bool showFace;
	final Color ink;
	final Color pupil;

	@override
	void paint(Canvas canvas, Size size) {
		final center = Offset(size.width / 2, size.height * 0.56);
		final radius = size.shortestSide * 0.36;
		final lobes = 3 + seed % 4;
		final wobble = 0.06 + (seed >> 4) % 5 * 0.015;

		if (horns) {
			final hornPaint = Paint()..color = palette.accent;
			for (final side in const [-1.0, 1.0]) {
				final base = center + Offset(side * radius * 0.45, -radius * 0.78);
				canvas.drawPath(
					Path()
						..moveTo(base.dx - radius * 0.16, base.dy + radius * 0.08)
						..lineTo(base.dx + side * radius * 0.18, base.dy - radius * 0.48)
						..lineTo(base.dx + radius * 0.16, base.dy + radius * 0.08)
						..close(),
					hornPaint,
				);
			}
		}

		final body = Path();
		const steps = 72;
		for (var i = 0; i <= steps; i++) {
			final angle = i / steps * 2 * math.pi;
			final r = radius * (1 + wobble * math.sin(angle * lobes));
			final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r * 0.92);
			i == 0 ? body.moveTo(point.dx, point.dy) : body.lineTo(point.dx, point.dy);
		}
		body.close();
		canvas.drawPath(body, Paint()..color = palette.body);
		canvas.drawPath(
			body,
			Paint()
				..color = palette.accent
				..style = PaintingStyle.stroke
				..strokeWidth = size.shortestSide * 0.025,
		);

		if (!showFace) {
			return;
		}
		final eyes = 1 + (seed >> 8) % 3;
		final eyeRadius = radius * (eyes == 1 ? 0.26 : 0.18);
		for (var i = 0; i < eyes; i++) {
			final dx = eyes == 1 ? 0.0 : (i - (eyes - 1) / 2) * radius * 0.55;
			final eye = center + Offset(dx, -radius * 0.18);
			canvas.drawCircle(eye, eyeRadius, Paint()..color = ink);
			canvas.drawCircle(eye + Offset(0, eyeRadius * 0.2), eyeRadius * 0.5, Paint()..color = pupil);
		}
		final mouth = Path()
			..moveTo(center.dx - radius * 0.3, center.dy + radius * 0.3)
			..quadraticBezierTo(center.dx, center.dy + radius * (0.45 + (seed >> 12) % 3 * 0.08), center.dx + radius * 0.3, center.dy + radius * 0.3);
		canvas.drawPath(
			mouth,
			Paint()
				..color = palette.accent
				..style = PaintingStyle.stroke
				..strokeCap = StrokeCap.round
				..strokeWidth = size.shortestSide * 0.03,
		);
	}

	@override
	bool shouldRepaint(_MonsterPainter old) =>
		old.seed != seed || old.palette.body != palette.body || old.showFace != showFace || old.ink != ink;
}
