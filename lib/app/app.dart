import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import 'home_shell.dart';

/// Traditional Chinese (Taiwan), the app's only locale for now.
const Locale appLocale = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW');

/// Root widget: theme (light/dark, NFR-08) and localization.
class WordMonsterApp extends StatelessWidget {
	const WordMonsterApp({super.key});

	static const Color seedColor = Color(0xFF5B4BC4);

	@override
	Widget build(BuildContext context) {
		return MaterialApp(
			onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
			theme: ThemeData(colorSchemeSeed: seedColor, brightness: Brightness.light),
			darkTheme: ThemeData(colorSchemeSeed: seedColor, brightness: Brightness.dark),
			locale: appLocale,
			supportedLocales: const [appLocale],
			localizationsDelegates: const [
				AppLocalizations.delegate,
				...GlobalMaterialLocalizations.delegates,
			],
			home: const HomeShell(),
		);
	}
}
