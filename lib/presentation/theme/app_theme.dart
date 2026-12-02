import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart' show Rarity;

/// Semantic palette extensions for learning feedback, FSRS ratings, streaks,
/// and monster rarity tiers. Calibrated for both light and dark themes (NFR-08).
@immutable
class AppColors extends ThemeExtension<AppColors> {
	const AppColors({
		required this.heroStart,
		required this.heroEnd,
		required this.onHero,
		required this.streak,
		required this.streakContainer,
		required this.success,
		required this.successContainer,
		required this.onSuccessContainer,
		required this.warning,
		required this.warningContainer,
		required this.onWarningContainer,
		required this.info,
		required this.infoContainer,
		required this.onInfoContainer,
		required this.danger,
		required this.dangerContainer,
		required this.onDangerContainer,
		required this.rarityCommon,
		required this.rarityCommonContainer,
		required this.rarityRare,
		required this.rarityRareContainer,
		required this.rarityEpic,
		required this.rarityEpicContainer,
		required this.cardBorder,
	});

	static const AppColors light = AppColors(
		heroStart: Color(0xFF4F3CC9),
		heroEnd: Color(0xFF7B61FF),
		onHero: Color(0xFFFFFFFF),
		streak: Color(0xFFE65100),
		streakContainer: Color(0xFFFFEDE0),
		success: Color(0xFF1B8A5A),
		successContainer: Color(0xFFDDF5EA),
		onSuccessContainer: Color(0xFF0A472D),
		warning: Color(0xFFC77700),
		warningContainer: Color(0xFFFFF1D6),
		onWarningContainer: Color(0xFF5C3400),
		info: Color(0xFF1E6BC9),
		infoContainer: Color(0xFFDFEEFF),
		onInfoContainer: Color(0xFF0B3569),
		danger: Color(0xFFD13438),
		dangerContainer: Color(0xFFFFE5E6),
		onDangerContainer: Color(0xFF690E12),
		rarityCommon: Color(0xFF0F8B7D),
		rarityCommonContainer: Color(0xFFE0F5F2),
		rarityRare: Color(0xFF3E52B8),
		rarityRareContainer: Color(0xFFE6EAFA),
		rarityEpic: Color(0xFFD96B00),
		rarityEpicContainer: Color(0xFFFFF0DB),
		cardBorder: Color(0xFFE6E1F0),
	);

	static const AppColors dark = AppColors(
		heroStart: Color(0xFF3A2B96),
		heroEnd: Color(0xFF5A42C8),
		onHero: Color(0xFFF6F3FF),
		streak: Color(0xFFFFB26B),
		streakContainer: Color(0xFF452408),
		success: Color(0xFF5ED49D),
		successContainer: Color(0xFF103B28),
		onSuccessContainer: Color(0xFFC2F5DC),
		warning: Color(0xFFFFC266),
		warningContainer: Color(0xFF452D08),
		onWarningContainer: Color(0xFFFFE4B8),
		info: Color(0xFF7AB8FF),
		infoContainer: Color(0xFF102E52),
		onInfoContainer: Color(0xFFD1E7FF),
		danger: Color(0xFFFF8589),
		dangerContainer: Color(0xFF4D1418),
		onDangerContainer: Color(0xFFFFD6D8),
		rarityCommon: Color(0xFF5AD2C5),
		rarityCommonContainer: Color(0xFF113632),
		rarityRare: Color(0xFF99A9F5),
		rarityRareContainer: Color(0xFF1D254D),
		rarityEpic: Color(0xFFFFB74D),
		rarityEpicContainer: Color(0xFF452A08),
		cardBorder: Color(0xFF2D2A38),
	);

	final Color heroStart;
	final Color heroEnd;
	final Color onHero;
	final Color streak;
	final Color streakContainer;
	final Color success;
	final Color successContainer;
	final Color onSuccessContainer;
	final Color warning;
	final Color warningContainer;
	final Color onWarningContainer;
	final Color info;
	final Color infoContainer;
	final Color onInfoContainer;
	final Color danger;
	final Color dangerContainer;
	final Color onDangerContainer;
	final Color rarityCommon;
	final Color rarityCommonContainer;
	final Color rarityRare;
	final Color rarityRareContainer;
	final Color rarityEpic;
	final Color rarityEpicContainer;
	final Color cardBorder;

	Color rarityColor(Rarity rarity) => switch (rarity) {
		Rarity.common => rarityCommon,
		Rarity.rare => rarityRare,
		Rarity.epic => rarityEpic,
	};

	Color rarityContainer(Rarity rarity) => switch (rarity) {
		Rarity.common => rarityCommonContainer,
		Rarity.rare => rarityRareContainer,
		Rarity.epic => rarityEpicContainer,
	};

	static AppColors of(BuildContext context) {
		final ext = Theme.of(context).extension<AppColors>();
		if (ext != null) {
			return ext;
		}
		return Theme.of(context).brightness == Brightness.dark ? dark : light;
	}

	@override
	AppColors copyWith({
		Color? heroStart,
		Color? heroEnd,
		Color? onHero,
		Color? streak,
		Color? streakContainer,
		Color? success,
		Color? successContainer,
		Color? onSuccessContainer,
		Color? warning,
		Color? warningContainer,
		Color? onWarningContainer,
		Color? info,
		Color? infoContainer,
		Color? onInfoContainer,
		Color? danger,
		Color? dangerContainer,
		Color? onDangerContainer,
		Color? rarityCommon,
		Color? rarityCommonContainer,
		Color? rarityRare,
		Color? rarityRareContainer,
		Color? rarityEpic,
		Color? rarityEpicContainer,
		Color? cardBorder,
	}) => AppColors(
		heroStart: heroStart ?? this.heroStart,
		heroEnd: heroEnd ?? this.heroEnd,
		onHero: onHero ?? this.onHero,
		streak: streak ?? this.streak,
		streakContainer: streakContainer ?? this.streakContainer,
		success: success ?? this.success,
		successContainer: successContainer ?? this.successContainer,
		onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
		warning: warning ?? this.warning,
		warningContainer: warningContainer ?? this.warningContainer,
		onWarningContainer: onWarningContainer ?? this.onWarningContainer,
		info: info ?? this.info,
		infoContainer: infoContainer ?? this.infoContainer,
		onInfoContainer: onInfoContainer ?? this.onInfoContainer,
		danger: danger ?? this.danger,
		dangerContainer: dangerContainer ?? this.dangerContainer,
		onDangerContainer: onDangerContainer ?? this.onDangerContainer,
		rarityCommon: rarityCommon ?? this.rarityCommon,
		rarityCommonContainer: rarityCommonContainer ?? this.rarityCommonContainer,
		rarityRare: rarityRare ?? this.rarityRare,
		rarityRareContainer: rarityRareContainer ?? this.rarityRareContainer,
		rarityEpic: rarityEpic ?? this.rarityEpic,
		rarityEpicContainer: rarityEpicContainer ?? this.rarityEpicContainer,
		cardBorder: cardBorder ?? this.cardBorder,
	);

	@override
	AppColors lerp(AppColors? other, double t) {
		if (other == null) {
			return this;
		}
		return AppColors(
			heroStart: Color.lerp(heroStart, other.heroStart, t)!,
			heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
			onHero: Color.lerp(onHero, other.onHero, t)!,
			streak: Color.lerp(streak, other.streak, t)!,
			streakContainer: Color.lerp(streakContainer, other.streakContainer, t)!,
			success: Color.lerp(success, other.success, t)!,
			successContainer: Color.lerp(successContainer, other.successContainer, t)!,
			onSuccessContainer: Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
			warning: Color.lerp(warning, other.warning, t)!,
			warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
			onWarningContainer: Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
			info: Color.lerp(info, other.info, t)!,
			infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
			onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
			danger: Color.lerp(danger, other.danger, t)!,
			dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
			onDangerContainer: Color.lerp(onDangerContainer, other.onDangerContainer, t)!,
			rarityCommon: Color.lerp(rarityCommon, other.rarityCommon, t)!,
			rarityCommonContainer: Color.lerp(rarityCommonContainer, other.rarityCommonContainer, t)!,
			rarityRare: Color.lerp(rarityRare, other.rarityRare, t)!,
			rarityRareContainer: Color.lerp(rarityRareContainer, other.rarityRareContainer, t)!,
			rarityEpic: Color.lerp(rarityEpic, other.rarityEpic, t)!,
			rarityEpicContainer: Color.lerp(rarityEpicContainer, other.rarityEpicContainer, t)!,
			cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
		);
	}
}

/// Centralized Material 3 visual design system for WordMonster.
abstract final class AppTheme {
	static const Color seedColor = Color(0xFF5B4BC4);

	static ThemeData light() => _build(Brightness.light, AppColors.light);
	static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

	static ThemeData _build(Brightness brightness, AppColors colors) {
		final isDark = brightness == Brightness.dark;
		final scheme = ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness);
		final base = ThemeData(
			useMaterial3: true,
			colorScheme: scheme,
			brightness: brightness,
		);

		final textTheme = base.textTheme.copyWith(
			displaySmall: base.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
			headlineMedium: base.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
			headlineSmall: base.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
			titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
			titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
			titleSmall: base.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
			labelLarge: base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
		);

		final surfaceCard = isDark ? scheme.surfaceContainerLow : scheme.surface;

		return base.copyWith(
			textTheme: textTheme,
			extensions: [colors],
			appBarTheme: AppBarTheme(
				centerTitle: false,
				elevation: 0,
				scrolledUnderElevation: 0,
				backgroundColor: scheme.surface,
				foregroundColor: scheme.onSurface,
				titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
			),
			cardTheme: CardThemeData(
				elevation: 0,
				color: surfaceCard,
				surfaceTintColor: Colors.transparent,
				margin: EdgeInsets.zero,
				shape: RoundedRectangleBorder(
					borderRadius: BorderRadius.circular(18),
					side: BorderSide(color: colors.cardBorder, width: 1),
				),
			),
			filledButtonTheme: FilledButtonThemeData(
				style: FilledButton.styleFrom(
					minimumSize: const Size(0, 50),
					padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
					shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
					textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
				).copyWith(
					side: WidgetStateProperty.resolveWith((states) {
						if (states.contains(WidgetState.focused)) {
							return BorderSide(color: isDark ? Colors.white : scheme.onSurface, width: 2.5);
						}
						return BorderSide.none;
					}),
				),
			),
			outlinedButtonTheme: OutlinedButtonThemeData(
				style: OutlinedButton.styleFrom(
					minimumSize: const Size(0, 48),
					padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
					shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
					textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
				).copyWith(
					side: WidgetStateProperty.resolveWith((states) {
						if (states.contains(WidgetState.focused)) {
							return BorderSide(color: scheme.primary, width: 2.5);
						}
						return BorderSide(color: scheme.outlineVariant);
					}),
				),
			),
			textButtonTheme: TextButtonThemeData(
				style: TextButton.styleFrom(
					shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
					textStyle: textTheme.labelLarge,
				),
			),
			floatingActionButtonTheme: FloatingActionButtonThemeData(
				elevation: 2,
				highlightElevation: 4,
				shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
			),
			inputDecorationTheme: InputDecorationTheme(
				filled: true,
				fillColor: isDark ? scheme.surfaceContainerHigh : scheme.surfaceContainerLowest,
				contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
				border: OutlineInputBorder(
					borderRadius: BorderRadius.circular(14),
					borderSide: BorderSide(color: colors.cardBorder),
				),
				enabledBorder: OutlineInputBorder(
					borderRadius: BorderRadius.circular(14),
					borderSide: BorderSide(color: colors.cardBorder),
				),
				focusedBorder: OutlineInputBorder(
					borderRadius: BorderRadius.circular(14),
					borderSide: BorderSide(color: scheme.primary, width: 1.6),
				),
			),
			chipTheme: base.chipTheme.copyWith(
				shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
				side: BorderSide(color: colors.cardBorder),
			),
			dividerTheme: DividerThemeData(
				color: colors.cardBorder,
				thickness: 1,
			),
			navigationBarTheme: NavigationBarThemeData(
				height: 68,
				elevation: 0,
				backgroundColor: isDark ? scheme.surfaceContainerLow : scheme.surface,
				indicatorColor: scheme.primaryContainer,
				labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
				labelTextStyle: WidgetStateProperty.resolveWith((states) {
					final selected = states.contains(WidgetState.selected);
					return textTheme.labelSmall?.copyWith(
						fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
						color: selected ? scheme.primary : scheme.onSurfaceVariant,
					);
				}),
				iconTheme: WidgetStateProperty.resolveWith((states) {
					final selected = states.contains(WidgetState.selected);
					return IconThemeData(
						color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
						size: 24,
					);
				}),
			),
			navigationRailTheme: NavigationRailThemeData(
				backgroundColor: isDark ? scheme.surfaceContainerLow : scheme.surface,
				indicatorColor: scheme.primaryContainer,
				selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer, size: 24),
				unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 24),
				selectedLabelTextStyle: textTheme.labelLarge?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
				unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
			),
			dialogTheme: DialogThemeData(
				shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
				surfaceTintColor: Colors.transparent,
			),
			snackBarTheme: SnackBarThemeData(
				behavior: SnackBarBehavior.floating,
				shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
			),
			progressIndicatorTheme: ProgressIndicatorThemeData(
				borderRadius: BorderRadius.circular(999),
			),
			sliderTheme: base.sliderTheme.copyWith(
				trackHeight: 5,
				showValueIndicator: ShowValueIndicator.onDrag,
			),
			segmentedButtonTheme: SegmentedButtonThemeData(
				style: SegmentedButton.styleFrom(
					shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
				),
			),
		);
	}
}
