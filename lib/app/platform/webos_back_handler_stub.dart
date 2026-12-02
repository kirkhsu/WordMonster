import 'package:material_ui/material_ui.dart';

/// No-op on native platforms; Android/iOS handle Back natively.
class WebOsBackHandler extends StatelessWidget {
	const WebOsBackHandler({super.key, required this.navigatorKey, required this.child});

	final GlobalKey<NavigatorState> navigatorKey;
	final Widget child;

	@override
	Widget build(BuildContext context) => child;
}
