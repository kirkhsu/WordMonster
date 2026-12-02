import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../application/progress/progress_query_service.dart';
import '../../domain/domain.dart' show QueueType;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/failure_view.dart';
import '../settings/settings_page.dart';
import '../study/study_page.dart';
import '../theme/app_theme.dart';
import 'today_cubit.dart';

class TodayPage extends StatelessWidget {
	const TodayPage({super.key});

	@override
	Widget build(BuildContext context) {
		return BlocProvider(
			create: (_) => TodayCubit(study: locator(), progress: locator())..load(),
			child: const _TodayView(),
		);
	}
}

class _TodayView extends StatelessWidget {
	const _TodayView();

	Future<void> _openStudy(BuildContext context, QueueType type) async {
		final cubit = context.read<TodayCubit>();
		await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StudyPage(queueType: type)));
		await cubit.load();
	}

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final colors = AppColors.of(context);
		return Scaffold(
			appBar: AppBar(
				title: Row(
					children: [
						Container(
							width: 32,
							height: 32,
							decoration: BoxDecoration(
								gradient: LinearGradient(
									colors: [colors.heroStart, colors.heroEnd],
									begin: Alignment.topLeft,
									end: Alignment.bottomRight,
								),
								borderRadius: BorderRadius.circular(10),
							),
							child: Icon(Icons.auto_stories_rounded, size: 18, color: colors.onHero),
						),
						const SizedBox(width: 10),
						Text(l10n.todayTitle),
					],
				),
				actions: [
					Padding(
						padding: const EdgeInsets.only(right: 8),
						child: IconButton.filledTonal(
							key: const Key('today.settings'),
							tooltip: l10n.settingsTitle,
							style: IconButton.styleFrom(
								backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
							),
							icon: const Icon(Icons.settings_outlined),
							onPressed: () async {
								final cubit = context.read<TodayCubit>();
								await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
								await cubit.load();
							},
						),
					),
				],
			),
			body: BlocBuilder<TodayCubit, TodayState>(
				builder: (context, state) => switch (state) {
					TodayLoading() => const Center(child: CircularProgressIndicator()),
					TodayFailure(:final error) => FailureView(
						message: ErrorMessages.of(l10n, error),
						onRetry: context.read<TodayCubit>().load,
					),
					TodayLoaded(:final overview, :final summary) => ListView(
						padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
						children: [
							_LevelHeroCard(summary: summary),
							const SizedBox(height: 16),
							Row(
								children: [
									Expanded(
										child: _WorkloadCard(
											label: l10n.todayDueCount,
											value: '${overview.dueCount}',
											icon: Icons.schedule_rounded,
											tint: colors.warning,
											container: colors.warningContainer,
										),
									),
									const SizedBox(width: 10),
									Expanded(
										child: _WorkloadCard(
											label: l10n.todayNewCount,
											value: '${overview.newAvailable}',
											icon: Icons.auto_awesome_rounded,
											tint: colors.info,
											container: colors.infoContainer,
										),
									),
									const SizedBox(width: 10),
									Expanded(
										child: _WorkloadCard(
											label: l10n.todayReviewedCount,
											value: '${summary.today.reviewCount}',
											icon: Icons.check_circle_rounded,
											tint: colors.success,
											container: colors.successContainer,
										),
									),
								],
							),
							const SizedBox(height: 24),
							if (overview.hasWork)
								SizedBox(
									height: 56,
									child: FilledButton.icon(
										key: const Key('today.startDaily'),
										icon: const Icon(Icons.play_arrow_rounded, size: 24),
										label: Text(l10n.todayStartDaily),
										onPressed: () => _openStudy(context, QueueType.daily),
									),
								)
							else
								_AllDoneBanner(message: l10n.todayAllDone),
							const SizedBox(height: 12),
							SizedBox(
								height: 52,
								child: OutlinedButton.icon(
									key: const Key('today.startWeak'),
									icon: const Icon(Icons.fitness_center_rounded, size: 20),
									label: Text(l10n.todayStartWeak),
									onPressed: () => _openStudy(context, QueueType.weak),
								),
							),
						],
					),
				},
			),
		);
	}
}

class _LevelHeroCard extends StatelessWidget {
	const _LevelHeroCard({required this.summary});

	final ProgressSummary summary;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final colors = AppColors.of(context);
		final into = summary.expIntoLevel;
		final toNext = summary.expToNextLevel;
		final total = into + toNext;
		final progress = total == 0 ? 1.0 : (into / total).clamp(0.0, 1.0);

		return Container(
			decoration: BoxDecoration(
				gradient: LinearGradient(
					colors: [colors.heroStart, colors.heroEnd],
					begin: Alignment.topLeft,
					end: Alignment.bottomRight,
				),
				borderRadius: BorderRadius.circular(22),
				boxShadow: [
					BoxShadow(
						color: colors.heroStart.withValues(alpha: 0.28),
						blurRadius: 18,
						offset: const Offset(0, 8),
					),
				],
			),
			child: Stack(
				children: [
					Positioned(
						right: -24,
						top: -28,
						child: Container(
							width: 112,
							height: 112,
							decoration: BoxDecoration(
								shape: BoxShape.circle,
								color: colors.onHero.withValues(alpha: 0.08),
							),
						),
					),
					Positioned(
						right: 48,
						bottom: -36,
						child: Container(
							width: 80,
							height: 80,
							decoration: BoxDecoration(
								shape: BoxShape.circle,
								color: colors.onHero.withValues(alpha: 0.06),
							),
						),
					),
					Padding(
						padding: const EdgeInsets.all(20),
						child: Column(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								Row(
									children: [
										Container(
											padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
											decoration: BoxDecoration(
												color: colors.onHero.withValues(alpha: 0.18),
												borderRadius: BorderRadius.circular(999),
											),
											child: Row(
												mainAxisSize: MainAxisSize.min,
												children: [
													Icon(Icons.shield_rounded, size: 18, color: colors.onHero),
													const SizedBox(width: 6),
													Text(
														l10n.todayLevel(summary.level.value),
														style: theme.textTheme.titleMedium?.copyWith(color: colors.onHero, fontWeight: FontWeight.w700),
													),
												],
											),
										),
										const Spacer(),
										Container(
											padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
											decoration: BoxDecoration(
												color: Colors.black.withValues(alpha: 0.18),
												borderRadius: BorderRadius.circular(999),
											),
											child: Row(
												mainAxisSize: MainAxisSize.min,
												children: [
													const Icon(Icons.local_fire_department_rounded, size: 18, color: Color(0xFFFFCA64)),
													const SizedBox(width: 4),
													Text(
														'${l10n.todayStreak} ${l10n.todayStreakDays(summary.currentStreak)}',
														style: theme.textTheme.labelMedium?.copyWith(color: colors.onHero, fontWeight: FontWeight.w600),
													),
												],
											),
										),
									],
								),
								const SizedBox(height: 20),
								ClipRRect(
									borderRadius: BorderRadius.circular(999),
									child: LinearProgressIndicator(
										value: progress,
										minHeight: 10,
										backgroundColor: colors.onHero.withValues(alpha: 0.22),
										valueColor: AlwaysStoppedAnimation<Color>(colors.onHero),
									),
								),
								const SizedBox(height: 10),
								Text(
									l10n.todayExpToNext(toNext),
									style: theme.textTheme.bodySmall?.copyWith(color: colors.onHero.withValues(alpha: 0.9)),
								),
							],
						),
					),
				],
			),
		);
	}
}

class _WorkloadCard extends StatelessWidget {
	const _WorkloadCard({
		required this.label,
		required this.value,
		required this.icon,
		required this.tint,
		required this.container,
	});

	final String label;
	final String value;
	final IconData icon;
	final Color tint;
	final Color container;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		return Card(
			child: Padding(
				padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
				child: Column(
					children: [
						Container(
							width: 36,
							height: 36,
							decoration: BoxDecoration(
								color: container,
								borderRadius: BorderRadius.circular(11),
							),
							child: Icon(icon, size: 20, color: tint),
						),
						const SizedBox(height: 10),
						Text(
							value,
							style: theme.textTheme.headlineMedium?.copyWith(
								fontFeatures: const [FontFeature.tabularFigures()],
							),
						),
						const SizedBox(height: 4),
						Text(
							label,
							textAlign: TextAlign.center,
							maxLines: 1,
							overflow: TextOverflow.ellipsis,
							style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
						),
					],
				),
			),
		);
	}
}

class _AllDoneBanner extends StatelessWidget {
	const _AllDoneBanner({required this.message});

	final String message;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		final colors = AppColors.of(context);
		return Container(
			padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
			decoration: BoxDecoration(
				color: colors.successContainer,
				borderRadius: BorderRadius.circular(18),
				border: Border.all(color: colors.success.withValues(alpha: 0.3)),
			),
			child: Row(
				mainAxisAlignment: MainAxisAlignment.center,
				children: [
					Icon(Icons.verified_rounded, color: colors.success, size: 26),
					const SizedBox(width: 10),
					Flexible(
						child: Text(
							message,
							textAlign: TextAlign.center,
							style: theme.textTheme.titleMedium?.copyWith(
								color: colors.onSuccessContainer,
								fontWeight: FontWeight.w700,
							),
						),
					),
				],
			),
		);
	}
}
