import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../application/collection/collection_service.dart';
import '../../domain/domain.dart' show Rarity;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/error_reporter.dart';
import '../common/failure_view.dart';
import '../monster/monster_avatar.dart';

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
						CollectionLoaded(:final entries) => CustomScrollView(
							slivers: [
								SliverPadding(
									padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
									sliver: SliverToBoxAdapter(
										child: Text(
											l10n.collectionProgress(entries.where((e) => e.owned != null).length, entries.length),
											key: const Key('collection.progress'),
											style: Theme.of(context).textTheme.titleMedium,
										),
									),
								),
								SliverPadding(
									padding: const EdgeInsets.all(16),
									sliver: SliverGrid.extent(
										maxCrossAxisExtent: 180,
										mainAxisSpacing: 12,
										crossAxisSpacing: 12,
										childAspectRatio: 0.8,
										children: [for (final entry in entries) _MonsterCard(entry: entry)],
									),
								),
							],
						),
					},
				),
			),
		);
	}
}

class _MonsterCard extends StatelessWidget {
	const _MonsterCard({required this.entry});

	final BestiaryEntry entry;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final owned = entry.owned;
		final rarity = switch (entry.species.rarity) {
			Rarity.common => l10n.rarityCommon,
			Rarity.rare => l10n.rarityRare,
			Rarity.epic => l10n.rarityEpic,
		};
		return Card(
			key: Key('collection.${entry.species.id.value}'),
			child: Padding(
				padding: const EdgeInsets.all(8),
				child: Column(
					children: [
						Expanded(child: MonsterAvatar(species: entry.species, size: 100, silhouette: owned == null)),
						Text(owned == null ? l10n.collectionUnknown : entry.species.name, style: theme.textTheme.titleSmall),
						Text(
							owned == null ? rarity : '$rarity・${l10n.collectionLevel(owned.level.value)}',
							style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
						),
					],
				),
			),
		);
	}
}
