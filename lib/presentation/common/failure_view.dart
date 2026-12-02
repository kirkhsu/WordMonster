import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';

/// Centered error message with a retry button.
class FailureView extends StatelessWidget {
	const FailureView({super.key, required this.message, required this.onRetry});

	final String message;
	final VoidCallback onRetry;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		final colors = AppColors.of(context);
		return Center(
			child: Padding(
				padding: const EdgeInsets.all(28),
				child: ConstrainedBox(
					constraints: const BoxConstraints(maxWidth: 360),
					child: Column(
						mainAxisSize: MainAxisSize.min,
						children: [
							Container(
								width: 64,
								height: 64,
								decoration: BoxDecoration(
									color: colors.dangerContainer,
									shape: BoxShape.circle,
								),
								child: Icon(Icons.error_outline_rounded, size: 32, color: colors.danger),
							),
							const SizedBox(height: 16),
							Text(
								message,
								textAlign: TextAlign.center,
								style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurface),
							),
							const SizedBox(height: 20),
							OutlinedButton.icon(
								onPressed: onRetry,
								icon: const Icon(Icons.refresh_rounded, size: 18),
								label: Text(AppLocalizations.of(context).actionRetry),
							),
						],
					),
				),
			),
		);
	}
}
