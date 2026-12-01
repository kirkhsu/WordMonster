import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/progress/progress_query_service.dart';
import '../../application/study/study_service.dart';
import '../common/error_reporter.dart';

sealed class TodayState {
	const TodayState();
}

final class TodayLoading extends TodayState {
	const TodayLoading();
}

final class TodayLoaded extends TodayState {
	const TodayLoaded({required this.overview, required this.summary});

	final TodayOverview overview;
	final ProgressSummary summary;
}

final class TodayFailure extends TodayState {
	const TodayFailure(this.error);

	final Object error;
}

/// View model of the home screen (FR-05, FR-09).
class TodayCubit extends Cubit<TodayState> {
	TodayCubit({required StudyService study, required ProgressQueryService progress})
		: _study = study,
			_progress = progress,
			super(const TodayLoading());

	final StudyService _study;
	final ProgressQueryService _progress;

	Future<void> load() async {
		emit(const TodayLoading());
		try {
			final overview = await _study.getTodayOverview();
			final summary = await _progress.getSummary();
			emit(TodayLoaded(overview: overview, summary: summary));
		} catch (error, stackTrace) {
			reportError('TodayCubit.load', error, stackTrace);
			emit(TodayFailure(error));
		}
	}
}
