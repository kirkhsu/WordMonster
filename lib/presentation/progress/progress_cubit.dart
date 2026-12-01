import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/ports/stats_query.dart';
import '../../application/progress/progress_query_service.dart';
import '../../domain/domain.dart';
import '../common/error_reporter.dart';

sealed class ProgressState {
	const ProgressState();
}

final class ProgressLoading extends ProgressState {
	const ProgressLoading();
}

final class ProgressLoaded extends ProgressState {
	const ProgressLoaded({
		required this.summary,
		required this.mastery,
		required this.forecast,
		required this.history,
	});

	final ProgressSummary summary;
	final MasteryDistribution mastery;
	final List<DueForecastEntry> forecast;
	final List<DailyActivity> history;
}

final class ProgressFailure extends ProgressState {
	const ProgressFailure(this.error);

	final Object error;
}

/// View model of the statistics screen (FR-09, FR-10).
class ProgressCubit extends Cubit<ProgressState> {
	ProgressCubit({required ProgressQueryService progress, required Clock clock})
		: _progress = progress,
			_clock = clock,
			super(const ProgressLoading());

	static const int chartDays = 14;

	final ProgressQueryService _progress;
	final Clock _clock;

	Future<void> load() async {
		emit(const ProgressLoading());
		try {
			final today = StudyDay.of(_clock.now());
			var from = today;
			for (var i = 1; i < chartDays; i++) {
				from = from.previous();
			}
			emit(ProgressLoaded(
				summary: await _progress.getSummary(),
				mastery: await _progress.getMasteryDistribution(),
				forecast: await _progress.getDueForecast(chartDays),
				history: await _progress.getActivityHistory(from, today),
			));
		} catch (error, stackTrace) {
			reportError('ProgressCubit.load', error, stackTrace);
			emit(ProgressFailure(error));
		}
	}
}
