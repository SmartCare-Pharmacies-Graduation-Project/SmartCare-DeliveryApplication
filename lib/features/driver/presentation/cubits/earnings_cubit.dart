import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/earnings.dart';
import '../../data/repositories/driver_repository.dart';

enum EarningsRange {
  today('النهارده'),
  week('آخر ٧ أيام'),
  month('آخر ٣٠ يوم');

  const EarningsRange(this.label);
  final String label;

  DateTime startFrom(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (this) {
      EarningsRange.today => today,
      EarningsRange.week => today.subtract(const Duration(days: 6)),
      EarningsRange.month => today.subtract(const Duration(days: 29)),
    };
  }
}

class EarningsState {
  const EarningsState(this.range, {this.data, this.error});

  final EarningsRange range;
  final Earnings? data;
  final String? error;
}

class EarningsCubit extends Cubit<EarningsState> {
  EarningsCubit(this._repository)
    : super(const EarningsState(EarningsRange.today));

  final DriverRepository _repository;

  Future<void> load([EarningsRange? range]) async {
    final selected = range ?? state.range;
    emit(EarningsState(selected));
    final now = DateTime.now();
    final result = await _repository.earnings(selected.startFrom(now), now);
    if (isClosed || state.range != selected) return;
    emit(
      result.fold(
        (f) => EarningsState(selected, error: f.message),
        (data) => EarningsState(selected, data: data),
      ),
    );
  }
}
