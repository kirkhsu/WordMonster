import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Directory for checkpoint screenshots: --dart-define=SHOT_DIR=/abs/path.
const String shotDir = String.fromEnvironment('SHOT_DIR');

/// Key of the RepaintBoundary that wraps the app under test.
final GlobalKey captureKey = GlobalKey();

/// Wraps the app so frames can be captured from the render tree itself
/// (external X11 captures of the GL window proved to lag one frame behind).
Widget capturable(Widget app) => RepaintBoundary(key: captureKey, child: app);

/// Settles the UI and, when [shotDir] is set, saves the current frame as
/// `<shotDir>/<name>.png`.
Future<void> checkpoint(WidgetTester tester, String name) async {
	await tester.pumpAndSettle();
	if (shotDir.isEmpty) {
		return;
	}
	final boundary = captureKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
	final image = await boundary.toImage();
	final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
	image.dispose();
	await File('$shotDir/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
}
