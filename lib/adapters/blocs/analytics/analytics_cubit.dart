import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/latest_subscription.dart';
import 'package:fynans/entities/monthly_analytics.dart';
import 'package:fynans/use_cases/get_monthly_analytics.dart';
import 'analytics_state.dart';

/// Streams a month's analytics, recomputing whenever the stored transactions
/// change — so an SMS import or a new manual entry shows up without the user
/// having to re-pick the month.
class AnalyticsCubit extends Cubit<AnalyticsState> {
  final GetMonthlyAnalytics _getMonthlyAnalytics;
  final _month = LatestSubscription<MonthlyAnalytics>();

  AnalyticsCubit(this._getMonthlyAnalytics) : super(AnalyticsInitial());

  /// Subscribes to [month]'s analytics, replacing any previous subscription.
  Future<void> loadAnalytics(DateTime month) async {
    await _month.switchTo(
      () => _getMonthlyAnalytics.watch(month),
      onStart: () => emit(AnalyticsLoadInProgress()),
      onData: (analytics) => emit(AnalyticsLoadSuccess(analytics)),
      onError: (error) => emit(AnalyticsLoadFailure(error.toString())),
    );
  }

  @override
  Future<void> close() async {
    await _month.dispose();
    return super.close();
  }
}
