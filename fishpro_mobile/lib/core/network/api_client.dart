import 'dart:async';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/session_storage.dart';
import 'api_exception.dart';

/// Callback invoked when token refresh fails and the user must re-authenticate.
typedef SessionExpiredCallback = FutureOr<void> Function();

/// Centralized HTTP client configured for `fco-b` DRF `TokenAuthentication`.
class ApiClient {
  ApiClient({
    required this._sessionStorage,
    Dio? dio,
    this._onSessionExpired,
  }) : dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: AppConfig.connectTimeout,
                receiveTimeout: AppConfig.receiveTimeout,
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                  'X-Client-App': 'fishpro-mobile',
                },
              ),
            ) {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _handleRequest,
        onError: _handleError,
      ),
    );
  }

  final Dio dio;
  final SessionStorage _sessionStorage;
  SessionExpiredCallback? _onSessionExpired;
  Completer<String?>? _refreshCompleter;

  set onSessionExpired(SessionExpiredCallback? callback) {
    _onSessionExpired = callback;
  }

  static const _publicAuthPaths = <String>[
    '/auth/login/',
    '/auth/register/',
    '/auth/refresh/',
  ];

  bool _isPublicAuthPath(String path) {
    return _publicAuthPaths.any((p) => path.endsWith(p));
  }

  Future<void> _handleRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicAuthPath(options.path)) {
      final session = await _sessionStorage.readSession();
      if (session != null && session.token.isNotEmpty) {
        options.headers['Authorization'] = 'Token ${session.token}';
      }
    }
    handler.next(options);
  }

  Future<void> _handleError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = error.requestOptions;
    final isUnauthorized = error.response?.statusCode == 401;
    final alreadyRetried = requestOptions.extra['retried'] == true;

    if (isUnauthorized && !alreadyRetried && !_isPublicAuthPath(requestOptions.path)) {
      final newToken = await _tryRefreshToken();
      if (newToken != null && newToken.isNotEmpty) {
        requestOptions.extra['retried'] = true;
        requestOptions.headers['Authorization'] = 'Token $newToken';
        try {
          final response = await dio.fetch<dynamic>(requestOptions);
          handler.resolve(response);
          return;
        } on DioException catch (retryError) {
          handler.next(retryError);
          return;
        }
      }
    }

    handler.next(error);
  }

  Future<String?> _tryRefreshToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<String?>();
    try {
      final current = await _sessionStorage.readSession();
      if (current == null || current.refreshToken.isEmpty) {
        await _expireSession();
        _refreshCompleter!.complete(null);
        return null;
      }

      // Use a clean Dio instance without auth interceptors to avoid loops.
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: dio.options.baseUrl,
          connectTimeout: AppConfig.connectTimeout,
          receiveTimeout: AppConfig.receiveTimeout,
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Client-App': 'fishpro-mobile',
          },
        ),
      );

      final response = await refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh/',
        data: {'refresh_token': current.refreshToken},
      );

      final data = response.data ?? const {};
      final newToken = data['token'] as String? ?? '';
      final newRefresh = data['refresh_token'] as String? ?? current.refreshToken;

      if (newToken.isEmpty) {
        await _expireSession();
        _refreshCompleter!.complete(null);
        return null;
      }

      await _sessionStorage.saveSession(
        current.copyWith(token: newToken, refreshToken: newRefresh),
      );
      _refreshCompleter!.complete(newToken);
      return newToken;
    } catch (_) {
      await _expireSession();
      _refreshCompleter!.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> _expireSession() async {
    await _sessionStorage.clearSession();
    await _onSessionExpired?.call();
  }

  /// Executes a GET request and unwraps [DioException] into [ApiException].
  Future<Map<String, dynamic>> getMap(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      return response.data ?? const {};
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Executes a POST request and unwraps [DioException] into [ApiException].
  Future<Map<String, dynamic>> postMap(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        path,
        data: data,
      );
      return response.data ?? const {};
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Executes a PATCH request and unwraps [DioException] into [ApiException].
  Future<Map<String, dynamic>> patchMap(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        path,
        data: data,
      );
      return response.data ?? const {};
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
