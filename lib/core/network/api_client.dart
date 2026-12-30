import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../apiservices/token_storage_service.dart';
import '../errors/app_failure.dart';

/// Talks to the SmartCare API: adds the token, refreshes it once on 401 and
/// unwraps the `{succeeded, message, errorsBag, data}` envelope.
class ApiClient {
  ApiClient(this._tokens, {Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'https://smartcarepharmacy.tryasp.net/',
      ),
      connectTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: _attachToken, onError: _recover),
    );
  }

  final Dio _dio;
  final TokenStorageService _tokens;
  final _expired = StreamController<void>.broadcast();
  Future<bool>? _refreshing;

  /// Fires when the session can no longer be refreshed.
  Stream<void> get sessionExpired => _expired.stream;

  Future<Either<AppFailure, T>> send<T>(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(dynamic data) parse,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      final json = response.data;
      if (json is! Map) {
        return const Left(AppFailure('رد غير مفهوم من الخادم.'));
      }
      if (json['succeeded'] != true) {
        return Left(
          AppFailure(
            AppFailure.translate(json['message'] as String?, 400),
            FailureKind.rejected,
          ),
        );
      }
      return Right(parse(json['data']));
    } catch (error) {
      return Left(AppFailure.from(error));
    }
  }

  Future<void> _attachToken(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokens.getAccessToken();
    if (token != null && !options.path.startsWith('api/auth/refresh')) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<void> _recover(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    final isAuthCall =
        request.path.startsWith('api/auth/') &&
        !request.path.endsWith('logout') &&
        !request.path.endsWith('change-password');
    if (error.response?.statusCode != 401 ||
        isAuthCall ||
        request.extra['retried'] == true) {
      return handler.next(error);
    }

    // Refresh tokens rotate, so concurrent 401s must share one refresh call.
    final refreshed = await (_refreshing ??= _refresh().whenComplete(
      () => _refreshing = null,
    ));
    if (!refreshed) return handler.next(error);

    try {
      request.extra['retried'] = true;
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<bool> _refresh() async {
    final access = await _tokens.getAccessToken();
    final refresh = await _tokens.getRefreshToken();
    if (access == null || refresh == null) return _expire();
    try {
      final response = await _dio.post<dynamic>(
        'api/auth/refresh-token',
        data: {'accessToken': access, 'refreshToken': refresh},
      );
      final data = response.data['data'];
      await _tokens.saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
      return true;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      // A network blip must not sign the rider out.
      return status == 400 || status == 401 ? _expire() : false;
    } catch (_) {
      // An unexpected body must still release the waiting requests.
      return false;
    }
  }

  Future<bool> _expire() async {
    await _tokens.clearTokens();
    _expired.add(null);
    return false;
  }
}
