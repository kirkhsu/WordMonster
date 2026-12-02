import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../application/collection/collection_service.dart';
import '../../domain/domain.dart' show Rarity;
import '../../l10n/generated/app_localizations.dart';
import '../common/adaptive_layout.dart';
import '../common/error_messages.dart';
import '../common/error_reporter.dart';
import '../common/failure_view.dart';
import '../monster/monster_avatar.dart';
import '../theme/app_theme.dart';

sealed class CollectionState {
	const CollectionState();
}

final class CollectionLoading extends CollectionState {
	const CollectionLoading();
}

final class CollectionLoaded extends CollectionState {
	const CollectionLoaded(this.entries);

	final List<BestiaryEntry> entries;
}

final class CollectionFailure extends CollectionState {
	const CollectionFailure(this.error);

	final Object error;
}

/// View model of the bestiary (FR-11).
class CollectionCubit extends Cubit<CollectionState> {
	CollectionCubit(this._service) : super(const CollectionLoading());

	final CollectionService _service;

	Future<void> load() async {
		try {
			emit(CollectionLoaded(await _service.bestiary()));
		} catch (error, stackTrace) {
			reportError('CollectionCubit.load', error, stackTrace);
			emit(CollectionFailure(error));
		}
	}
}

class CollectionPage extends StatelessWidget {
	const CollectionPage({super.key});

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		return BlocProvider(
			create: (_) => CollectionCubit(locator())..load(),
			child: Scaffold(
				appBar: AppBar(title: Text(l10n.collectionTitle)),
				body: BlocBuilder<CollectionCubit, CollectionState>(
					builder: (context, state) => switch (state) {
						CollectionLoading() => const Center(child: CircularProgressIndicator()),
						CollectionFailure(:final error) => FailureView(
							message: ErrorMessages.of(l10n, error),
							onRetry: context.read<CollectionCubit>().load,
						),
						CollectionLoaded(:final entries) => _BestiaryGrid(entries: entries),
					},
				),
			),
		);
	}
}

class _BestiaryGrid extends StatelessWidget {
	const _BestiaryGrid({required this.entries});

	final List<BestiaryEntry> entries;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final ownedCount = entries.where((e) => e.owned != null).length;
		final ratio = entries.isEmpty ? 0.0 : ownedCount / entries.length;
		final percent = (ratio * 100).round();

		final pad = AdaptiveLayout.horizontalPadding(context);

		return AdaptiveContent(
			maxWidth: 1120,
			child: CustomScrollView(
				slivers: [
					SliverPadding(
						padding: EdgeInsets.fromLTRB(pad, 8, pad, 4),
						sliver: SliverToBoxAdapter(
							child: Card(
								child: Padding(
									padding: const EdgeInsets.all(16),
									child: Column(
										crossAxisAlignment: CrossAxisAlignment.start,
										children: [
											Row(
												children: [
													Container(
														width: 36,
														height: 36,
														decoration: BoxDecoration(
															color: theme.colorScheme.primaryContainer,
															borderRadius: BorderRadius.circular(11),
														),
														child: Icon(Icons.auto_awesome_rounded, size: 20, color: theme.colorScheme.onPrimaryContainer),
													),
													const SizedBox(width: 12),
													Expanded(
														child: Text(
															l10n.collectionProgress(ownedCount, entries.length),
															key: const Key('collection.progress'),
															style: theme.textTheme.titleMedium,
														),
													),
													Text(
														'$percent%',
														style: theme.textTheme.titleSmall?.copyWith(
															color: theme.colorScheme.primary,
															fontFeatures: const [FontFeature.tabularFigures()],
														),
													),
												],
											),
											const SizedBox(height: 12),
											ClipRRect(
												borderRadius: BorderRadius.circular(999),
												child: LinearProgressIndicator(
													value: ratio,
													minHeight: 8,
													backgroundColor: theme.colorScheme.surfaceContainerHighest,
												),
											),
										],
									),
								),
							),
						),
					),
					SliverPadding(
						padding: EdgeInsets.fromLTRB(pad, 12, pad, 24),
						sliver: SliverGrid.extent(
							maxCrossAxisExtent: 196,
							mainAxisSpacing: 12,
							crossAxisSpacing: 12,
							childAspectRatio: 0.78,
							children: [for (final entry in entries) _MonsterCard(entry: entry)],
						),
					),
				],
			),
		);
	}
}

class _MonsterCard extends StatelessWidget {
	const _MonsterCard({required this.entry});

	final BestiaryEntry entry;

	String _rarityLabel(AppLocalizations l10n, Rarity rarity) => switch (rarity) {
		Rarity.common => l10n.rarityCommon,
		Rarity.rare => l10n.rarityRare,
		Rarity.epic => l10n.rarityEpic,
	};

	void _showDetail(BuildContext context) {
		final owned = entry.owned;
		if (owned == null) {
			return;
		}
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final colors = AppColors.of(context);
		final rarityColor = colors.rarityColor(entry.species.rarity);
		final rarityBg = colors.rarityContainer(entry.species.rarity);
		final rarity = _rarityLabel(l10n, entry.species.rarity);

		showModalBottomSheet<void>(
			context: context,
			showDragHandle: true,
			builder: (context) => SafeArea(
				child: Padding(
					padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
					child: Column(
						mainAxisSize: MainAxisSize.min,
						children: [
							Container(
								padding: const EdgeInsets.all(16),
								decoration: BoxDecoration(
									color: rarityBg.withValues(alpha: 0.6),
									shape: BoxShape.circle,
								),
								child: MonsterAvatar(species: entry.species, size: 132),
							),
							const SizedBox(height: 16),
							Text(entry.species.name, style: theme.textTheme.headlineSmall),
							const SizedBox(height: 6),
							Container(
								padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
								decoration: BoxDecoration(
									color: rarityBg,
									borderRadius: BorderRadius.circular(999),
								),
								child: Text(
									'$rarity・${l10n.collectionLevel(owned.level.value)}',
									style: theme.textTheme.labelMedium?.copyWith(color: rarityColor, fontWeight: FontWeight.w700),
								),
							),
							const SizedBox(height: 20),
							Row(
								children: [
									Expanded(
										child: _DetailStat(
											icon: Icons.favorite_rounded,
											color: colors.danger,
											label: 'HP',
											value: '${entry.species.baseHp}',
										),
									),
									const SizedBox(width: 10),
									Expanded(
										child: _DetailStat(
											icon: Icons.flash_on_rounded,
											color: colors.warning,
											label: 'ATK',
											value: '${entry.species.attack}',
										),
									),
									const SizedBox(width: 10),
									Expanded(
										child: _DetailStat(
											icon: Icons.stars_rounded,
											color: theme.colorScheme.primary,
											label: 'EXP',
											value: '${owned.exp}',
										),
									),
								],
							),
						],
					),
				),
			),
		);
	}

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final scheme = theme.colorScheme;
		final colors = AppColors.of(context);
		final owned = entry.owned;
		final rarity = _rarityLabel(l10n, entry.species.rarity);
		final rarityColor = colors.rarityColor(entry.species.rarity);
		final rarityBg = colors.rarityContainer(entry.species.rarity);

		return FocusableCard(
			key: Key('collection.${entry.species.id.value}'),
			borderColor: owned != null ? rarityColor.withValues(alpha: 0.45) : colors.cardBorder,
			borderWidth: owned != null ? 1.4 : 1,
			onTap: owned != null ? () => _showDetail(context) : null,
			child: Container(
				decoration: owned != null
					? BoxDecoration(
						gradient: LinearGradient(
							begin: Alignment.topCenter,
							end: Alignment.bottomCenter,
							colors: [
								rarityBg.withValues(alpha: 0.55),
								scheme.surface,
							],
						),
					)
					: null,
				padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
				child: Column(
					children: [
						Expanded(
							child: Center(
								child: MonsterAvatar(species: entry.species, size: 100, silhouette: owned == null),
							),
						),
						const SizedBox(height: 6),
						Text(
							owned == null ? l10n.collectionUnknown : entry.species.name,
							maxLines: 1,
							overflow: TextOverflow.ellipsis,
							style: theme.textTheme.titleSmall?.copyWith(
								color: owned == null ? scheme.onSurfaceVariant : scheme.onSurface,
							),
						),
						const SizedBox(height: 4),
						Container(
							padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
							decoration: BoxDecoration(
								color: owned != null ? rarityBg : scheme.surfaceContainerHighest.withValues(alpha: 0.7),
								borderRadius: BorderRadius.circular(999),
							),
							child: Text(
								owned == null ? rarity : '$rarity・${l10n.collectionLevel(owned.level.value)}',
								maxLines: 1,
								overflow: TextOverflow.ellipsis,
								style: theme.textTheme.labelSmall?.copyWith(
									color: owned != null ? rarityColor : scheme.onSurfaceVariant,
									fontWeight: FontWeight.w600,
								),
							),
						),
					],
				),
			),
		);
	}
}

class _DetailStat extends StatelessWidget {
	const _DetailStat({required this.icon, required this.color, required this.label, required this.value});

	final IconData icon;
	final Color color;
	final String label;
	final String value;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		return Container(
			padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
			decoration: BoxDecoration(
				color: theme.colorScheme.surfaceContainerLow,
				borderRadius: BorderRadius.circular(14),
				border: Border.all(color: AppColors.of(context).cardBorder),
			),
			child: Column(
				children: [
					Icon(icon, size: 18, color: color),
					const SizedBox(height: 4),
					Text(value, style: theme.textTheme.titleMedium),
					Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
				],
			),
		);
	}
}
