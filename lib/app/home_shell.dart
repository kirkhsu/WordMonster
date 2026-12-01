import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../presentation/battle/battle_lobby_page.dart';
import '../presentation/collection/collection_page.dart';
import '../presentation/deck/decks_page.dart';
import '../presentation/progress/progress_page.dart';
import '../presentation/today/today_page.dart';

/// Bottom navigation between the top-level sections.
class HomeShell extends StatefulWidget {
	const HomeShell({super.key});

	@override
	State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
	int _index = 0;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		return Scaffold(
			// Rebuilt on every switch so each section shows fresh data
			// (e.g. new cards right after an import).
			body: switch (_index) {
				0 => const TodayPage(),
				1 => const DecksPage(),
				2 => const BattleLobbyPage(),
				3 => const CollectionPage(),
				_ => const ProgressPage(),
			},
			bottomNavigationBar: NavigationBar(
				selectedIndex: _index,
				onDestinationSelected: (index) => setState(() => _index = index),
				destinations: [
					NavigationDestination(icon: const Icon(Icons.today_outlined), selectedIcon: const Icon(Icons.today), label: l10n.navToday),
					NavigationDestination(icon: const Icon(Icons.style_outlined), selectedIcon: const Icon(Icons.style), label: l10n.navDecks),
					NavigationDestination(icon: const Icon(Icons.sports_martial_arts_outlined), selectedIcon: const Icon(Icons.sports_martial_arts), label: l10n.navBattle),
					NavigationDestination(icon: const Icon(Icons.pets_outlined), selectedIcon: const Icon(Icons.pets), label: l10n.navCollection),
					NavigationDestination(icon: const Icon(Icons.insights_outlined), selectedIcon: const Icon(Icons.insights), label: l10n.navProgress),
				],
			),
		);
	}
}
