import 'dart:js_interop';

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Intercepts LG webOS TV remote Back button (`keyCode == 461`, `GoBack`,
/// `XF86Back`) and translates it into a Flutter [Navigator.maybePop] call.
/// At the root route on webOS, closes the packaged app cleanly.
class WebOsBackHandler extends StatefulWidget {
	const WebOsBackHandler({super.key, required this.navigatorKey, required this.child});

	final GlobalKey<NavigatorState> navigatorKey;
	final Widget child;

	@override
	State<WebOsBackHandler> createState() => _WebOsBackHandlerState();
}

class _WebOsBackHandlerState extends State<WebOsBackHandler> {
	late final JSFunction _listener;

	@override
	void initState() {
		super.initState();
		_listener = ((web.KeyboardEvent event) {
			final key = event.key;
			final isWebOsBack = event.keyCode == 461 || key == 'GoBack' || key == 'XF86Back';
			if (!isWebOsBack) {
				return;
			}
			event.preventDefault();
			final navigator = widget.navigatorKey.currentState;
			if (navigator != null && navigator.canPop()) {
				navigator.maybePop();
			} else if (event.keyCode == 461) {
				web.window.close();
			}
		}).toJS;
		web.window.addEventListener('keydown', _listener);
	}

	@override
	void dispose() {
		web.window.removeEventListener('keydown', _listener);
		super.dispose();
	}

	@override
	Widget build(BuildContext context) => widget.child;
}
