import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/session_repository.dart';

enum SessionStatus { checking, signedOut, signedIn }

class SessionState {
  const SessionState(this.status, {this.busy = false, this.error});

  final SessionStatus status;
  final bool busy;
  final String? error;
}

class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._repository)
    : super(const SessionState(SessionStatus.checking)) {
    _expiry = _repository.sessionExpired.listen((_) {
      emit(
        const SessionState(
          SessionStatus.signedOut,
          error: 'انتهت الجلسة، سجّل دخول من جديد.',
        ),
      );
    });
    _restore();
  }

  final SessionRepository _repository;
  late final StreamSubscription<void> _expiry;

  Future<void> _restore() async {
    var signedIn = false;
    try {
      signedIn = await _repository.hasSession();
    } catch (_) {
      // Unreadable secure storage means the rider has to sign in again.
    }
    emit(
      SessionState(signedIn ? SessionStatus.signedIn : SessionStatus.signedOut),
    );
  }

  Future<void> login(String email, String password) async {
    emit(const SessionState(SessionStatus.signedOut, busy: true));
    final result = await _repository.login(email.trim(), password);
    emit(
      result.fold(
        (f) => SessionState(SessionStatus.signedOut, error: f.message),
        (_) => const SessionState(SessionStatus.signedIn),
      ),
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    emit(const SessionState(SessionStatus.signedOut));
  }

  @override
  Future<void> close() {
    _expiry.cancel();
    return super.close();
  }
}
