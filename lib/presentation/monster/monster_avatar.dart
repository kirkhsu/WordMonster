import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';

/// Expressive procedural monster illustration derived deterministically from
/// the species id (silhouette shape, ears/wings, eyes, expression) and rarity
/// (layered gradient palette, aura, horns/crown).
///
/// [silhouette] hides face and color details of species that have not been
/// captured yet.
class MonsterAvatar extends StatelessWidget {
	const MonsterAvatar({super.key, required this.species, this.size = 120, this.silhouette = false});

	final MonsterSpecies species;
	final double size;
	final bool silhouette;

	@override
	Widget build(BuildContext context) {
		final scheme = Theme.of(context).colorScheme;
		final isDark = Theme.of(context).brightness == Brightness.dark;
		final silhouetteColor = scheme.onSurface.withValues(alpha: isDark ? 0.22 : 0.16);
		final silhouetteStroke = scheme.onSurface.withValues(alpha: isDark ? 0.34 : 0.24);
		return Semantics(
			label: silhouette ? null : species.name,
			image: true,
			child: SizedBox.square(
				dimension: size,
				child: CustomPaint(
					painter: _MonsterPainter(
						seed: _stableHash(species.id.value),
						rarity: species.rarity,
						palette: silhouette
							? _Palette(
								bodyLight: silhouetteColor,
								bodyDark: silhouetteColor,
								accent: silhouetteStroke,
								belly: silhouetteColor,
								cheek: Colors.transparent,
								glow: Colors.transparent,
							)
							: _Palette.of(species.rarity, _stableHash(species.id.value)),
						showFace: !silhouette,
						sclera: Colors.white,
						pupil: const Color(0xFF1A1826),
						shadowColor: (isDark ? Colors.black : const Color(0xFF2B235A)).withValues(alpha: silhouette ? 0.08 : 0.16),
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
	const _Palette({
		required this.bodyLight,
		required this.bodyDark,
		required this.accent,
		required this.belly,
		required this.cheek,
		required this.glow,
	});

	factory _Palette.of(Rarity rarity, int seed) {
		final variant = (seed >> 2) % 3;
		return switch (rarity) {
			Rarity.common => switch (variant) {
				0 => const _Palette(
					bodyLight: Color(0xFF63D2C6),
					bodyDark: Color(0xFF23968B),
					accent: Color(0xFF0E5E57),
					belly: Color(0xFFC5F5EE),
					cheek: Color(0xFFFF8FA3),
					glow: Color(0xFF4DB6AC),
				),
				1 => const _Palette(
					bodyLight: Color(0xFF7FD99B),
					bodyDark: Color(0xFF339E5C),
					accent: Color(0xFF176135),
					belly: Color(0xFFD5F7DF),
					cheek: Color(0xFFFF96A8),
					glow: Color(0xFF56C47A),
				),
				_ => const _Palette(
					bodyLight: Color(0xFF75C6F5),
					bodyDark: Color(0xFF2D84C7),
					accent: Color(0xFF144E7D),
					belly: Color(0xFFD4EEFD),
					cheek: Color(0xFFFF92A5),
					glow: Color(0xFF4BA9E8),
				),
			},
			Rarity.rare => switch (variant) {
				0 => const _Palette(
					bodyLight: Color(0xFF9AA8F8),
					bodyDark: Color(0xFF5262CC),
					accent: Color(0xFF28348A),
					belly: Color(0xFFDEE3FF),
					cheek: Color(0xFFFF85B3),
					glow: Color(0xFF7986CB),
				),
				1 => const _Palette(
					bodyLight: Color(0xFFB794F6),
					bodyDark: Color(0xFF7348C9),
					accent: Color(0xFF3E1F7A),
					belly: Color(0xFFEBDDFF),
					cheek: Color(0xFFFF8CB8),
					glow: Color(0xFF9B72F2),
				),
				_ => const _Palette(
					bodyLight: Color(0xFF70D6F5),
					bodyDark: Color(0xFF2F78C4),
					accent: Color(0xFF1A4278),
					belly: Color(0xFFD6F2FF),
					cheek: Color(0xFFFF94B2),
					glow: Color(0xFF50B8E7),
				),
			},
			Rarity.epic => switch (variant) {
				0 => const _Palette(
					bodyLight: Color(0xFFFFCF6E),
					bodyDark: Color(0xFFE67A19),
					accent: Color(0xFF8C3B00),
					belly: Color(0xFFFFF0C4),
					cheek: Color(0xFFFF6E6E),
					glow: Color(0xFFFFB74D),
				),
				1 => const _Palette(
					bodyLight: Color(0xFFFF9B73),
					bodyDark: Color(0xFFD94436),
					accent: Color(0xFF7D1B14),
					belly: Color(0xFFFFDFD1),
					cheek: Color(0xFFFFC168),
					glow: Color(0xFFFF7A59),
				),
				_ => const _Palette(
					bodyLight: Color(0xFFF69BE5),
					bodyDark: Color(0xFF9F3DB8),
					accent: Color(0xFF58186B),
					belly: Color(0xFFFCE0F7),
					cheek: Color(0xFFFFC266),
					glow: Color(0xFFDA74F0),
				),
			},
		};
	}

	final Color bodyLight;
	final Color bodyDark;
	final Color accent;
	final Color belly;
	final Color cheek;
	final Color glow;
}

class _MonsterPainter extends CustomPainter {
	_MonsterPainter({
		required this.seed,
		required this.rarity,
		required this.palette,
		required this.showFace,
		required this.sclera,
		required this.pupil,
		required this.shadowColor,
	});

	final int seed;
	final Rarity rarity;
	final _Palette palette;
	final bool showFace;
	final Color sclera;
	final Color pupil;
	final Color shadowColor;

	@override
	void paint(Canvas canvas, Size size) {
		final center = Offset(size.width / 2, size.height * 0.54);
		final radius = size.shortestSide * 0.34;
		final strokeWidth = math.max(1.2, size.shortestSide * 0.022);
		final lobes = 3 + seed % 4;
		final wobble = 0.045 + (seed >> 4) % 4 * 0.014;

		// Soft rarity aura behind rare and epic monsters
		if (showFace && rarity != Rarity.common) {
			final auraRadius = radius * (rarity == Rarity.epic ? 1.48 : 1.32);
			canvas.drawCircle(
				center,
				auraRadius,
				Paint()
					..shader = RadialGradient(
						colors: [
							palette.glow.withValues(alpha: rarity == Rarity.epic ? 0.34 : 0.22),
							palette.glow.withValues(alpha: 0.0),
						],
					).createShader(Rect.fromCircle(center: center, radius: auraRadius)),
			);
		}

		// Ground contact shadow
		canvas.drawOval(
			Rect.fromCenter(
				center: Offset(center.dx, center.dy + radius * 1.06),
				width: radius * 1.45,
				height: radius * 0.34,
			),
			Paint()..color = shadowColor,
		);

		// Side wings for epic or selected rare species
		final hasWings = rarity == Rarity.epic || (rarity == Rarity.rare && (seed >> 6) % 2 == 0);
		if (hasWings) {
			_drawWings(canvas, center, radius, strokeWidth);
		}

		// Cute stubby feet
		_drawFeet(canvas, center, radius, strokeWidth);

		// Ears / Horns / Crest on top
		_drawHeadgear(canvas, center, radius, strokeWidth);

		// Main organic body path
		final body = Path();
		const steps = 72;
		for (var i = 0; i <= steps; i++) {
			final angle = i / steps * 2 * math.pi;
			final r = radius * (1 + wobble * math.sin(angle * lobes + (seed % 3)));
			final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r * 0.92);
			i == 0 ? body.moveTo(point.dx, point.dy) : body.lineTo(point.dx, point.dy);
		}
		body.close();

		final bodyRect = Rect.fromCircle(center: center, radius: radius * 1.15);
		canvas.drawPath(
			body,
			Paint()
				..shader = RadialGradient(
					center: const Alignment(-0.35, -0.45),
					radius: 1.05,
					colors: [palette.bodyLight, palette.bodyDark],
				).createShader(bodyRect),
		);

		if (showFace) {
			// Clip inner shading details to body shape
			canvas.save();
			canvas.clipPath(body);

			// Soft belly patch
			canvas.drawOval(
				Rect.fromCenter(
					center: Offset(center.dx, center.dy + radius * 0.48),
					width: radius * 1.12,
					height: radius * 0.78,
				),
				Paint()..color = palette.belly.withValues(alpha: 0.55),
			);

			// Specular highlight bubble on upper-left
			canvas.save();
			canvas.translate(center.dx - radius * 0.34, center.dy - radius * 0.44);
			canvas.rotate(-0.45);
			canvas.drawOval(
				Rect.fromCenter(center: Offset.zero, width: radius * 0.48, height: radius * 0.22),
				Paint()..color = Colors.white.withValues(alpha: 0.34),
			);
			canvas.restore();

			canvas.restore();
		}

		// Crisp body outline
		canvas.drawPath(
			body,
			Paint()
				..color = palette.accent
				..style = PaintingStyle.stroke
				..strokeWidth = strokeWidth,
		);

		if (!showFace) {
			return;
		}

		// Face: eyes, catchlights, rosy cheeks, expressive mouth
		_drawFace(canvas, center, radius, strokeWidth);
	}

	void _drawWings(Canvas canvas, Offset center, double radius, double strokeWidth) {
		final fill = Paint()..color = palette.bodyLight.withValues(alpha: showFace ? 0.9 : 1.0);
		final stroke = Paint()
			..color = palette.accent
			..style = PaintingStyle.stroke
			..strokeWidth = strokeWidth
			..strokeJoin = StrokeJoin.round;

		for (final side in const [-1.0, 1.0]) {
			final wing = Path()
				..moveTo(center.dx + side * radius * 0.78, center.dy - radius * 0.05)
				..quadraticBezierTo(
					center.dx + side * radius * 1.48,
					center.dy - radius * 0.62,
					center.dx + side * radius * 1.38,
					center.dy + radius * 0.05,
				)
				..quadraticBezierTo(
					center.dx + side * radius * 1.18,
					center.dy + radius * 0.35,
					center.dx + side * radius * 0.76,
					center.dy + radius * 0.25,
				)
				..close();
			canvas.drawPath(wing, fill);
			canvas.drawPath(wing, stroke);
		}
	}

	void _drawFeet(Canvas canvas, Offset center, double radius, double strokeWidth) {
		final fill = Paint()..color = palette.bodyDark;
		final stroke = Paint()
			..color = palette.accent
			..style = PaintingStyle.stroke
			..strokeWidth = strokeWidth;

		for (final side in const [-1.0, 1.0]) {
			final footRect = Rect.fromCenter(
				center: Offset(center.dx + side * radius * 0.42, center.dy + radius * 0.86),
				width: radius * 0.42,
				height: radius * 0.26,
			);
			canvas.drawOval(footRect, fill);
			canvas.drawOval(footRect, stroke);
		}
	}

	void _drawHeadgear(Canvas canvas, Offset center, double radius, double strokeWidth) {
		final stroke = Paint()
			..color = palette.accent
			..style = PaintingStyle.stroke
			..strokeWidth = strokeWidth
			..strokeJoin = StrokeJoin.round;

		if (rarity == Rarity.epic) {
			// Curved horns + tiny jewel crest
			final hornPaint = Paint()..color = showFace ? const Color(0xFFFFE082) : palette.accent;
			for (final side in const [-1.0, 1.0]) {
				final base = center + Offset(side * radius * 0.44, -radius * 0.74);
				final horn = Path()
					..moveTo(base.dx - side * radius * 0.18, base.dy + radius * 0.14)
					..quadraticBezierTo(
						base.dx + side * radius * 0.06,
						base.dy - radius * 0.22,
						base.dx + side * radius * 0.26,
						base.dy - radius * 0.48,
					)
					..quadraticBezierTo(
						base.dx + side * radius * 0.28,
						base.dy - radius * 0.04,
						base.dx + side * radius * 0.16,
						base.dy + radius * 0.18,
					)
					..close();
				canvas.drawPath(horn, hornPaint);
				canvas.drawPath(horn, stroke);
			}
			// Crown diamond
			if (showFace) {
				final top = center + Offset(0, -radius * 0.96);
				final gem = Path()
					..moveTo(top.dx, top.dy - radius * 0.22)
					..lineTo(top.dx + radius * 0.15, top.dy)
					..lineTo(top.dx, top.dy + radius * 0.16)
					..lineTo(top.dx - radius * 0.15, top.dy)
					..close();
				canvas.drawPath(gem, Paint()..color = const Color(0xFFFFF59D));
				canvas.drawPath(gem, stroke);
			}
		} else if (rarity == Rarity.rare) {
			// Pointed cat/lynx ears
			final earPaint = Paint()..color = palette.bodyDark;
			for (final side in const [-1.0, 1.0]) {
				final base = center + Offset(side * radius * 0.46, -radius * 0.7);
				final ear = Path()
					..moveTo(base.dx - side * radius * 0.22, base.dy + radius * 0.18)
					..lineTo(base.dx + side * radius * 0.14, base.dy - radius * 0.38)
					..lineTo(base.dx + side * radius * 0.22, base.dy + radius * 0.2)
					..close();
				canvas.drawPath(ear, earPaint);
				canvas.drawPath(ear, stroke);
			}
		} else if ((seed >> 3) % 2 == 0) {
			// Playful rounded tuft/ears for common monsters
			final earPaint = Paint()..color = palette.bodyLight;
			for (final side in const [-1.0, 1.0]) {
				final earCenter = center + Offset(side * radius * 0.56, -radius * 0.72);
				canvas.drawCircle(earCenter, radius * 0.2, earPaint);
				canvas.drawCircle(earCenter, radius * 0.2, stroke);
			}
		}
	}

	void _drawFace(Canvas canvas, Offset center, double radius, double strokeWidth) {
		final eyes = 1 + (seed >> 8) % 3;
		final eyeRadius = radius * (eyes == 1 ? 0.27 : eyes == 2 ? 0.19 : 0.15);

		// Rosy cheeks
		final cheekPaint = Paint()..color = palette.cheek.withValues(alpha: 0.45);
		for (final side in const [-1.0, 1.0]) {
			canvas.drawOval(
				Rect.fromCenter(
					center: center + Offset(side * radius * 0.52, radius * 0.08),
					width: radius * 0.28,
					height: radius * 0.16,
				),
				cheekPaint,
			);
		}

		// Glossy eyes with catchlight
		for (var i = 0; i < eyes; i++) {
			final dx = eyes == 1 ? 0.0 : (i - (eyes - 1) / 2) * radius * (eyes == 2 ? 0.62 : 0.48);
			final dy = eyes == 3 && i == 1 ? -radius * 0.28 : -radius * 0.16;
			final eye = center + Offset(dx, dy);

			// Sclera
			canvas.drawCircle(eye, eyeRadius, Paint()..color = sclera);
			canvas.drawCircle(
				eye,
				eyeRadius,
				Paint()
					..color = palette.accent.withValues(alpha: 0.55)
					..style = PaintingStyle.stroke
					..strokeWidth = strokeWidth * 0.55,
			);

			// Pupil
			final pupilCenter = eye + Offset(0, eyeRadius * 0.14);
			canvas.drawCircle(pupilCenter, eyeRadius * 0.56, Paint()..color = pupil);

			// Primary catchlight dot + secondary tiny dot
			canvas.drawCircle(
				pupilCenter + Offset(-eyeRadius * 0.22, -eyeRadius * 0.22),
				eyeRadius * 0.22,
				Paint()..color = Colors.white,
			);
			canvas.drawCircle(
				pupilCenter + Offset(eyeRadius * 0.18, eyeRadius * 0.16),
				eyeRadius * 0.09,
				Paint()..color = Colors.white.withValues(alpha: 0.8),
			);
		}

		// Expressive mouth (smile / open grin / cute cat 'w')
		final mouthStyle = (seed >> 12) % 3;
		final mouthStroke = Paint()
			..color = palette.accent
			..style = PaintingStyle.stroke
			..strokeCap = StrokeCap.round
			..strokeJoin = StrokeJoin.round
			..strokeWidth = strokeWidth * 1.1;

		if (mouthStyle == 0) {
			// Warm happy smile
			final mouth = Path()
				..moveTo(center.dx - radius * 0.24, center.dy + radius * 0.22)
				..quadraticBezierTo(center.dx, center.dy + radius * 0.44, center.dx + radius * 0.24, center.dy + radius * 0.22);
			canvas.drawPath(mouth, mouthStroke);
		} else if (mouthStyle == 1) {
			// Cute 'w' cat smile
			final mouth = Path()
				..moveTo(center.dx - radius * 0.24, center.dy + radius * 0.24)
				..quadraticBezierTo(center.dx - radius * 0.12, center.dy + radius * 0.36, center.dx, center.dy + radius * 0.24)
				..quadraticBezierTo(center.dx + radius * 0.12, center.dy + radius * 0.36, center.dx + radius * 0.24, center.dy + radius * 0.24);
			canvas.drawPath(mouth, mouthStroke);
		} else {
			// Cheeky little grin with tiny fang
			final mouth = Path()
				..moveTo(center.dx - radius * 0.26, center.dy + radius * 0.2)
				..quadraticBezierTo(center.dx, center.dy + radius * 0.46, center.dx + radius * 0.26, center.dy + radius * 0.2)
				..close();
			canvas.drawPath(mouth, Paint()..color = palette.accent);
			final fang = Path()
				..moveTo(center.dx + radius * 0.08, center.dy + radius * 0.22)
				..lineTo(center.dx + radius * 0.14, center.dy + radius * 0.32)
				..lineTo(center.dx + radius * 0.19, center.dy + radius * 0.22)
				..close();
			canvas.drawPath(fang, Paint()..color = Colors.white);
		}
	}

	@override
	bool shouldRepaint(_MonsterPainter old) =>
		old.seed != seed ||
		old.rarity != rarity ||
		old.palette.bodyLight != palette.bodyLight ||
		old.showFace != showFace ||
		old.shadowColor != shadowColor;
}
