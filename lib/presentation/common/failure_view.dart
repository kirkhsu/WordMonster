import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// Centered error message with a retry button.
class FailureView extends StatelessWidget {
	const FailureView({super.key, required this.message, required this.onRetry});

	final String message;
	final VoidCallback onRetry;

	@override
	Widget build(BuildContext context) {
		return Center(
			child: Padding(
				padding: const EdgeInsets.all(24),
				child: Column(
					mainAxisSize: MainAxisSize.min,
					children: [
						Text(message, textAlign: TextAlign.center),
						const SizedBox(height: 12),
						OutlinedButton(onPressed: onRetry, child: Text(AppLocalizations.of(context).actionRetry)),
					],
				),
			),
		);
	}
}
