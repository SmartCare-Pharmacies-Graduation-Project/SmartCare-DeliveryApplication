import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/driver_profile.dart';
import '../../data/repositories/driver_repository.dart';
import '../../data/repositories/location_reporter.dart';
import 'notice.dart';

class DutyState {
  const DutyState({
    this.profile,
    this.position,
    this.sentAt,
    this.busy = false,
    this.error,
    this.locationWarning,
    this.notice,
  });

  final DriverProfile? profile;
  final Position? position;

  /// When the server last accepted a GPS fix.
  final DateTime? sentAt;
  final bool busy;

  /// Why the profile couldn't be loaded.
  final String? error;
  final String? locationWarning;
  final Notice? notice;

  DutyState copyWith({
    DriverProfile? profile,
    Position? position,
    DateTime? sentAt,
    bool? busy,
    String? Function()? error,
    String? Function()? locationWarning,
    Notice? notice,
  }) => DutyState(
    profile: profile ?? this.profile,
    position: position ?? this.position,
    sentAt: sentAt ?? this.sentAt,
    busy: busy ?? this.busy,
    error: error != null ? error() : this.error,
    locationWarning: locationWarning != null
        ? locationWarning()
        : this.locationWarning,
    notice: notice ?? this.notice,
  );
}

/// Owns the rider's shift and keeps the server's GPS fix fresh while on duty.
class DutyCubit extends Cubit<DutyState> {
  DutyCubit(this._repository, this._reporter) : super(const DutyState()) {
    refresh();
    // The dispatcher ignores riders whose fix is older than five minutes.
    _ticker = Timer.periodic(const Duration(seconds: 20), (_) {
      _reportIfOnDuty();
    });
  }

  final DriverRepository _repository;
  final LocationReporter _reporter;
  late final Timer _ticker;
  bool _reporting = false;

  Future<void> refresh() async {
    final result = await _repository.profile();
    if (isClosed) return;
    result.fold(
      (f) => emit(state.copyWith(error: () => f.message)),
      (p) => emit(state.copyWith(profile: p, error: () => null)),
    );
    if (state.position == null) await _reportIfOnDuty();
  }

  Future<void> setShift(ShiftStatus status) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    final result = await _repository.setShift(status);
    if (isClosed) return;
    result.fold(
      (f) => emit(state.copyWith(busy: false, notice: Notice.error(f.message))),
      (p) => emit(state.copyWith(busy: false, profile: p)),
    );
    await _reportIfOnDuty();
  }

  Future<void> _reportIfOnDuty() async {
    final shift = state.profile?.shift;
    // Off-duty riders are never tracked.
    if (_reporting || shift == null || shift == ShiftStatus.offline) return;
    _reporting = true;
    final result = await _reporter.report();
    _reporting = false;
    if (isClosed) return;
    result.fold(
      (f) => emit(state.copyWith(locationWarning: () => f.message)),
      (p) => emit(
        state.copyWith(
          position: p,
          sentAt: DateTime.now(),
          locationWarning: () => null,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _ticker.cancel();
    return super.close();
  }
}
