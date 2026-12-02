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
		required this.range,
		required this.forecast,
		required this.history,
	});

	final ProgressSummary summary;
	final MasteryDistribution mastery;

	/// Range shown by both charts; [forecast] and [history] have
	/// `range.days` entries each.
	final ChartRange range;
	final List<DueForecastEntry> forecast;
	final List<DailyActivity> history;
}

final class ProgressFailure extends ProgressState {
	const ProgressFailure(this.error);

	final Object error;
}

/// Range of the forecast and history charts (FR-10, OOD C-56): one bar per
/// study day, looking forward (forecast) and back (history) from today.
enum ChartRange {
	week(7),
	month(30);

	const ChartRange(this.days);

	final int days;
}

/// View model of the statistics screen (FR-09, FR-10).
class ProgressCubit extends Cubit<ProgressState> {
	ProgressCubit({required ProgressQueryService progress, required Clock clock})
		: _progress = progress,
			_clock = clock,
			super(const ProgressLoading());

	final ProgressQueryService _progress;
	final Clock _clock;
	ChartRange _range = ChartRange.week;

	/// Increases with every request so a slow, superseded response (e.g.
	/// after switching week -> month -> week quickly) is dropped.
	int _request = 0;

	Future<void> load() async {
		final request = ++_request;
		emit(const ProgressLoading());
		try {
			final summary = await _progress.getSummary();
			final mastery = await _progress.getMasteryDistribution();
			final (forecast, history) = await _charts(_range);
			if (_isCurrent(request)) {
				emit(ProgressLoaded(summary: summary, mastery: mastery, range: _range, forecast: forecast, history: history));
			}
		} catch (error, stackTrace) {
			_fail(request, 'ProgressCubit.load', error, stackTrace);
		}
	}

	/// Reloads only the charts; the rest of the screen stays on display.
	Future<void> selectRange(ChartRange range) async {
		final current = state;
		if (current is! ProgressLoaded || range == _range) {
			_range = range;
			return;
		}
		_range = range;
		final request = ++_request;
		try {
			final (forecast, history) = await _charts(range);
			if (_isCurrent(request)) {
				emit(ProgressLoaded(summary: current.summary, mastery: current.mastery, range: range, forecast: forecast, history: history));
			}
		} catch (error, stackTrace) {
			_fail(request, 'ProgressCubit.selectRange', error, stackTrace);
		}
	}

	Future<(List<DueForecastEntry>, List<DailyActivity>)> _charts(ChartRange range) async {
		final today = StudyDay.of(_clock.now());
		var from = today;
		for (var i = 1; i < range.days; i++) {
			from = from.previous();
		}
		final forecast = await _progress.getDueForecast(range.days);
		final history = await _progress.getActivityHistory(from, today);
		return (forecast, history);
	}

	bool _isCurrent(int request) => request == _request && !isClosed;

	void _fail(int request, String context, Object error, StackTrace stackTrace) {
		reportError(context, error, stackTrace);
		if (_isCurrent(request)) {
			emit(ProgressFailure(error));
		}
	}
}
