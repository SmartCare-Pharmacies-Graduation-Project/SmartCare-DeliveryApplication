import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../data/models/assignment.dart';
import '../../data/repositories/driver_repository.dart';
import '../../data/repositories/location_reporter.dart';
import 'notice.dart';

class AssignmentsState {
  const AssignmentsState({
    this.items = const [],
    this.loading = true,
    this.busyId,
    this.error,
    this.autoAccept = false,
    this.notice,
    this.changes = 0,
  });

  final List<Assignment> items;
  final bool loading;
  final String? busyId;
  final String? error;
  final bool autoAccept;
  final Notice? notice;

  /// Bumps after each rider action so the profile can be reloaded.
  final int changes;

  Assignment? byId(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  AssignmentsState copyWith({
    List<Assignment>? items,
    bool? loading,
    String? Function()? busyId,
    String? Function()? error,
    bool? autoAccept,
    Notice? notice,
    int? changes,
  }) =>
      AssignmentsState(
        items: items ?? this.items,
        loading: loading ?? this.loading,
        busyId: busyId != null ? busyId() : this.busyId,
        error: error != null ? error() : this.error,
        autoAccept: autoAccept ?? this.autoAccept,
        notice: notice ?? this.notice,
        changes: changes ?? this.changes,
      );
}

/// Polls the rider's assignments (the API has no push yet) and runs actions.
class AssignmentsCubit extends Cubit<AssignmentsState> {
  AssignmentsCubit(
    this._repository,
    this._reporter, {
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  })  : _storage = storage,
        super(const AssignmentsState()) {
    _start();
  }

  final DriverRepository _repository;
  final LocationReporter _reporter;
  final FlutterSecureStorage _storage;
  static const _autoAcceptKey = 'auto_accept';
  final _autoTried = <String>{};
  Timer? _poll;
  bool _refreshing = false;
  // Lets a poll that started before an action discard its stale list.
  int _revision = 0;

  Future<void> _start() async {
    try {
      final saved = await _storage.read(key: _autoAcceptKey);
      if (isClosed) return;
      emit(state.copyWith(autoAccept: saved == 'true'));
    } catch (_) {
      // The preference falls back to off.
    }
    if (isClosed) return;
    _poll = Timer.periodic(const Duration(seconds: 8), (_) => refresh());
    await refresh();
  }

  Future<void> setAutoAccept(bool value) async {
    emit(state.copyWith(autoAccept: value));
    await _storage.write(key: _autoAcceptKey, value: '$value');
    if (value) await refresh();
  }

  Future<void> refresh() async {
    if (_refreshing || state.busyId != null) return;
    _refreshing = true;
    final revision = _revision;
    final result = await _repository.assignments();
    _refreshing = false;
    if (isClosed || revision != _revision) return;
    result.fold(
      (f) => emit(state.copyWith(loading: false, error: () => f.message)),
      _apply,
    );
  }

  void _apply(List<Assignment> items) {
    final ids = {for (final a in items) a.id};
    final lost = state.items.any(
      (a) => a.status != AssignmentStatus.offered && !ids.contains(a.id),
    );
    final known = {for (final a in state.items) a.id};
    final fresh = items.where(
      (a) => a.status == AssignmentStatus.offered && !known.contains(a.id),
    );
    Notice? notice;
    if (lost) {
      notice = Notice(
        DialogTone.warning,
        'طلب اتسحب منك',
        'أحد طلباتك لم يعد مسنداً إليك.',
      );
    } else if (fresh.isNotEmpty && !state.autoAccept) {
      notice = Notice(
        DialogTone.info,
        'طلب جديد',
        'وصلك عرض توصيل، رد عليه قبل ما الوقت يخلص.',
      );
    }
    emit(state.copyWith(
      items: items,
      loading: false,
      error: () => null,
      notice: notice,
    ));
    if (state.autoAccept) _acceptNext();
  }

  void _acceptNext() {
    for (final a in state.items) {
      if (a.status == AssignmentStatus.offered && _autoTried.add(a.id)) {
        _run(
          a.id,
          () => _repository.act(a.id, DriverAction.accept),
          success: Notice(
            DialogTone.info,
            'قبول تلقائي',
            'قبلنا طلب جديد ليك، هتلاقيه في تبويب الطلبات.',
          ),
        );
        return;
      }
    }
  }

  Future<bool> act(String id, DriverAction action, {String? note}) => _run(id, () async {
        if (action.needsFreshLocation) {
          final location = await _reporter.report();
          final failure = location.fold((f) => f, (_) => null);
          if (failure != null) return Left<AppFailure, Assignment>(failure);
        }
        return _repository.act(id, action, note: note);
      });

  Future<bool> complete(String id, String code, double cash) => _run(
        id,
        () => _repository.complete(id, code, cash),
        success: Notice(
          DialogTone.success,
          'تم التسليم',
          'عاش! أرباح الطلب اتضافت لحسابك.',
        ),
      );

  Future<bool> fail(String id, FailureReason reason, String? note) => _run(
        id,
        () => _repository.fail(id, reason, note),
        success: Notice(
          DialogTone.warning,
          'سجّلنا المشكلة',
          'رجّع العبوة للصيدلية علشان يأكدوا استلامها.',
        ),
      );

  Future<bool> _run(
    String id,
    Result<Assignment> Function() call, {
    Notice? success,
  }) async {
    if (state.busyId != null) return false;
    _revision++;
    emit(state.copyWith(busyId: () => id));
    final result = await call();
    if (isClosed) return false;
    _revision++;
    final ok = result.fold(
      (f) {
        emit(state.copyWith(
          busyId: () => null,
          notice: Notice.error(f.message),
        ));
        return false;
      },
      (updated) {
        final keep = updated.status.isActive;
        emit(state.copyWith(
          busyId: () => null,
          items: [
            for (final a in state.items)
              if (a.id != id) a else if (keep) updated,
          ],
          notice: success,
          changes: state.changes + 1,
        ));
        return true;
      },
    );
    await refresh();
    return ok;
  }

  @override
  Future<void> close() {
    _poll?.cancel();
    return super.close();
  }
}
