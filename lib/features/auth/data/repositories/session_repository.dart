import 'package:dartz/dartz.dart';

import '../../../../core/apiservices/token_storage_service.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';

class SessionRepository {
  SessionRepository(this._api, this._tokens);

  final ApiClient _api;
  final TokenStorageService _tokens;

  Stream<void> get sessionExpired => _api.sessionExpired;

  Future<bool> hasSession() async => await _tokens.getRefreshToken() != null;

  /// Signs in and verifies the account is a delivery rider.
  Future<Either<AppFailure, Unit>> login(String email, String password) async {
    final result = await _api.send<Map<dynamic, dynamic>>(
      'POST',
      'api/auth/login',
      body: {'email': email, 'password': password},
      parse: (d) => d as Map,
    );
    return result.fold(Left.new, (data) async {
      await _tokens.saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
      final profile = await _api.send<Unit>(
        'GET',
        'api/delivery/me',
        parse: (_) => unit,
      );
      return profile.fold((failure) async {
        await _tokens.clearTokens();
        return Left(
          failure.kind == FailureKind.rejected
              ? const AppFailure('التطبيق ده لمناديب التوصيل بس.')
              : failure,
        );
      }, (_) => const Right(unit));
    });
  }

  /// Local sign-out always succeeds, even when the server can't be reached.
  Future<void> logout() async {
    await _api.send<Unit>('POST', 'api/auth/logout', parse: (_) => unit);
    await _tokens.clearTokens();
  }

  Future<Either<AppFailure, Unit>> changePassword(
    String current,
    String next,
  ) => _post('change-password', {
    'currentPassword': current,
    'newPassword': next,
  });

  Future<Either<AppFailure, Unit>> sendResetCode(String email) =>
      _post('send-reset-code', {'email': email});

  Future<Either<AppFailure, Unit>> resendResetCode(String email) =>
      _post('resend-reset-code', {'email': email});

  Future<Either<AppFailure, Unit>> confirmResetCode(
    String email,
    String code,
  ) => _post('confirm-reset-password-code', {'email': email, 'code': code});

  Future<Either<AppFailure, Unit>> resetPassword(String email, String next) =>
      _post('reset-password', {'email': email, 'newPassword': next});

  Future<Either<AppFailure, Unit>> _post(String path, Object body) =>
      _api.send<Unit>('POST', 'api/auth/$path', body: body, parse: (_) => unit);
}
