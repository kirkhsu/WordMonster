import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../presentation/battle/battle_lobby_page.dart';
import '../presentation/collection/collection_page.dart';
import '../presentation/common/adaptive_layout.dart';
import '../presentation/deck/decks_page.dart';
import '../presentation/progress/progress_page.dart';
import '../presentation/theme/app_theme.dart';
import '../presentation/today/today_page.dart';

/// Top-level navigation: bottom [NavigationBar] on phones, left [NavigationRail]
/// on Android TV / wide screens so D-Pad Left reaches tabs from anywhere.
class HomeShell extends StatefulWidget {
	const HomeShell({super.key});

	@override
	State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
	int _index = 0;

	Widget _currentPage() => switch (_index) {
		0 => const TodayPage(),
		1 => const DecksPage(),
		2 => const BattleLobbyPage(),
		3 => const CollectionPage(),
		_ => const ProgressPage(),
	};

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final colors = AppColors.of(context);
		final wide = AdaptiveLayout.isWide(context);
		final extended = AdaptiveLayout.isExtraWide(context);

		final items = [
			(Icons.today_outlined, Icons.today_rounded, l10n.navToday),
			(Icons.style_outlined, Icons.style_rounded, l10n.navDecks),
			(Icons.sports_martial_arts_outlined, Icons.sports_martial_arts_rounded, l10n.navBattle),
			(Icons.pets_outlined, Icons.pets_rounded, l10n.navCollection),
			(Icons.insights_outlined, Icons.insights_rounded, l10n.navProgress),
		];

		if (wide) {
			final theme = Theme.of(context);
			return Scaffold(
				body: SafeArea(
					child: Row(
						children: [
							NavigationRail(
								key: const Key('home.rail'),
								extended: extended,
								minExtendedWidth: 204,
								selectedIndex: _index,
								onDestinationSelected: (index) => setState(() => _index = index),
								labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
								leading: Padding(
									padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
									child: Row(
										mainAxisSize: MainAxisSize.min,
										children: [
											Container(
												width: 36,
												height: 36,
												decoration: BoxDecoration(
													gradient: LinearGradient(
														colors: [colors.heroStart, colors.heroEnd],
														begin: Alignment.topLeft,
														end: Alignment.bottomRight,
													),
													borderRadius: BorderRadius.circular(11),
												),
												child: Icon(Icons.auto_stories_rounded, size: 20, color: colors.onHero),
											),
											if (extended) ...[
												const SizedBox(width: 10),
												Text(l10n.appTitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
											],
										],
									),
								),
								destinations: [
									for (final (icon, selectedIcon, label) in items)
										NavigationRailDestination(
											icon: Icon(icon),
											selectedIcon: Icon(selectedIcon),
											label: Text(label),
										),
								],
							),
							VerticalDivider(width: 1, thickness: 1, color: colors.cardBorder),
							Expanded(child: _currentPage()),
						],
					),
				),
			);
		}

		return Scaffold(
			// Rebuilt on every switch so each section shows fresh data
			// (e.g. new cards right after an import).
			body: _currentPage(),
			bottomNavigationBar: DecoratedBox(
				decoration: BoxDecoration(
					border: Border(top: BorderSide(color: colors.cardBorder, width: 1)),
				),
				child: NavigationBar(
					selectedIndex: _index,
					onDestinationSelected: (index) => setState(() => _index = index),
					destinations: [
						for (final (icon, selectedIcon, label) in items)
							NavigationDestination(
								icon: Icon(icon),
								selectedIcon: Icon(selectedIcon),
								label: label,
							),
					],
				),
			),
		);
	}
}
