import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../presentation/theme/app_theme.dart';
import 'home_shell.dart';

/// Traditional Chinese (Taiwan), the app's only locale for now.
const Locale appLocale = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW');

/// Root widget: theme (light/dark, NFR-08), TV D-Pad shortcuts, and localization.
class WordMonsterApp extends StatelessWidget {
	const WordMonsterApp({super.key});

	static const Color seedColor = AppTheme.seedColor;

	@override
	Widget build(BuildContext context) {
		return MaterialApp(
			debugShowCheckedModeBanner: false,
			shortcuts: <ShortcutActivator, Intent>{
				...WidgetsApp.defaultShortcuts,
				// Android TV remote D-Pad Center / OK button activates focused controls.
				const SingleActivator(LogicalKeyboardKey.select): const ActivateIntent(),
				const SingleActivator(LogicalKeyboardKey.gameButtonA): const ActivateIntent(),
			},
			onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
			theme: AppTheme.light(),
			darkTheme: AppTheme.dark(),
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
