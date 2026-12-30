import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/session_repository.dart';

enum ResetStep { email, code, password, done }

class PasswordState {
  const PasswordState({
    this.step = ResetStep.email,
    this.email = '',
    this.busy = false,
    this.error,
    this.info,
  });

  final ResetStep step;
  final String email;
  final bool busy;
  final String? error;
  final String? info;
}

class PasswordCubit extends Cubit<PasswordState> {
  PasswordCubit(this._repository) : super(const PasswordState());

  final SessionRepository _repository;

  Future<void> sendCode(String email) => _run(
        _repository.sendResetCode(email.trim()),
        next: ResetStep.code,
        email: email.trim(),
      );

  Future<void> resend() => _run(
        _repository.resendResetCode(state.email),
        info: 'بعتنا كود جديد على بريدك.',
      );

  Future<void> confirm(String code) => _run(
        _repository.confirmResetCode(state.email, code.trim()),
        next: ResetStep.password,
      );

  Future<void> reset(String password) => _run(
        _repository.resetPassword(state.email, password),
        next: ResetStep.done,
      );

  Future<void> change(String current, String password) => _run(
        _repository.changePassword(current, password),
        next: ResetStep.done,
      );

  Future<void> _run(
    Future<Either<AppFailure, Unit>> call, {
    ResetStep? next,
    String? email,
    String? info,
  }) async {
    final step = state.step;
    final address = email ?? state.email;
    emit(PasswordState(step: step, email: address, busy: true));
    final result = await call;
    if (isClosed) return;
    emit(result.fold(
      (f) => PasswordState(step: step, email: address, error: f.message),
      (_) => PasswordState(step: next ?? step, email: address, info: info),
    ));
  }
}
