import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Responsive breakpoints for phone vs. tablet / desktop / Android TV (10-foot UI).
///
/// Android TV 1080p runs at 960x540dp (or 1280x720dp on 720p), while Flutter's
/// default phone/test viewport is <= 800dp wide. Using 840dp cleanly separates
/// compact mobile layouts from 16:9 living-room / desktop layouts.
abstract final class AdaptiveLayout {
	static const double wideBreakpoint = 840;
	static const double extraWideBreakpoint = 1100;

	static bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= wideBreakpoint;

	static bool isExtraWide(BuildContext context) => MediaQuery.sizeOf(context).width >= extraWideBreakpoint;

	/// Horizontal screen margin with gentle overscan breathing room on TV / wide displays.
	static double horizontalPadding(BuildContext context) => isWide(context) ? 28 : 16;
}

/// Constrains wide-screen content to a comfortable reading / TV safe width
/// while staying edge-to-edge on phones.
class AdaptiveContent extends StatelessWidget {
	const AdaptiveContent({
		super.key,
		required this.child,
		this.maxWidth = 1040,
	});

	final Widget child;
	final double maxWidth;

	@override
	Widget build(BuildContext context) {
		if (!AdaptiveLayout.isWide(context)) {
			return child;
		}
		return Align(
			alignment: Alignment.topCenter,
			child: ConstrainedBox(
				constraints: BoxConstraints(maxWidth: maxWidth),
				child: child,
			),
		);
	}
}

/// Interactive card with an unmistakable D-Pad / keyboard focus ring for
/// Android TV and desktop navigation.
class FocusableCard extends StatefulWidget {
	const FocusableCard({
		super.key,
		required this.child,
		this.onTap,
		this.color,
		this.borderColor,
		this.borderWidth = 1,
		this.borderRadius = 18,
		this.autofocus = false,
	});

	final Widget child;
	final VoidCallback? onTap;
	final Color? color;
	final Color? borderColor;
	final double borderWidth;
	final double borderRadius;
	final bool autofocus;

	@override
	State<FocusableCard> createState() => _FocusableCardState();
}

class _FocusableCardState extends State<FocusableCard> {
	bool _focused = false;

	@override
	Widget build(BuildContext context) {
		final scheme = Theme.of(context).colorScheme;
		final colors = AppColors.of(context);
		final effectiveBorder = _focused
			? BorderSide(color: scheme.primary, width: 2.5)
			: BorderSide(color: widget.borderColor ?? colors.cardBorder, width: widget.borderWidth);

		return AnimatedScale(
			scale: _focused ? 1.015 : 1.0,
			duration: const Duration(milliseconds: 130),
			curve: Curves.easeOutCubic,
			child: Card(
				color: widget.color,
				elevation: _focused ? 4 : 0,
				shadowColor: scheme.primary.withValues(alpha: 0.25),
				clipBehavior: Clip.antiAlias,
				shape: RoundedRectangleBorder(
					borderRadius: BorderRadius.circular(widget.borderRadius),
					side: effectiveBorder,
				),
				child: InkWell(
					autofocus: widget.autofocus,
					onTap: widget.onTap,
					onFocusChange: (focused) {
						if (mounted && _focused != focused) {
							setState(() => _focused = focused);
						}
					},
					focusColor: scheme.primary.withValues(alpha: 0.12),
					child: widget.child,
				),
			),
		);
	}
}
