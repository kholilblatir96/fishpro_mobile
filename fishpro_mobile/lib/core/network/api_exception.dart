import 'package:dio/dio.dart';

/// Typed exception representing API, validation, auth, or network errors.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isRateLimited => statusCode == 429;

  /// Converts a [DioException] from `fco-b` into a user-friendly [ApiException].
  factory ApiException.fromDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const ApiException(
        message: 'Koneksi ke server habis waktu. Periksa jaringan Anda.',
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return const ApiException(
        message:
            'Tidak dapat terhubung ke server FishPro. Pastikan server aktif dan koneksi internet tersedia.',
      );
    }

    // Prioritize the actual response payload from fco-b for any HTTP status.
    if (data is Map<String, dynamic>) {
      final parsed = _parseErrorPayload(data);
      if (parsed.message.isNotEmpty) {
        return ApiException(
          statusCode: statusCode,
          message: parsed.message,
          fieldErrors: parsed.fieldErrors,
        );
      }
    } else if (data is List && data.isNotEmpty) {
      return ApiException(
        statusCode: statusCode,
        message: data.first.toString(),
      );
    } else if (data is String && data.trim().isNotEmpty) {
      return ApiException(
        statusCode: statusCode,
        message: data.trim(),
      );
    }

    if (statusCode == 429) {
      return const ApiException(
        statusCode: 429,
        message: 'Terlalu banyak percobaan. Silakan tunggu sebentar lalu coba lagi.',
      );
    }

    if (statusCode == 401) {
      return const ApiException(
        statusCode: 401,
        message: 'Sesi Anda telah berakhir. Silakan login kembali.',
      );
    }

    if (statusCode == 403) {
      return const ApiException(
        statusCode: 403,
        message: 'Anda tidak memiliki izin untuk mengakses data ini.',
      );
    }

    if (statusCode != null && statusCode >= 500) {
      return ApiException(
        statusCode: statusCode,
        message: 'Terjadi gangguan pada server ($statusCode). Coba lagi nanti.',
      );
    }

    return ApiException(
      statusCode: statusCode,
      message: error.message ?? 'Terjadi kesalahan yang tidak diketahui.',
    );
  }

  static ({String message, Map<String, String> fieldErrors}) _parseErrorPayload(
    Map<String, dynamic> data,
  ) {
    final rawError = data['error'] ?? data['detail'] ?? data['message'];
    final fieldErrors = <String, String>{};

    if (rawError is String && rawError.isNotEmpty) {
      return (message: rawError, fieldErrors: fieldErrors);
    }

    if (rawError is Map<String, dynamic>) {
      _extractFieldErrors(rawError, fieldErrors);
      final firstMessage = fieldErrors.values.isNotEmpty
          ? fieldErrors.values.first
          : '';
      return (message: firstMessage, fieldErrors: fieldErrors);
    }

    if (rawError == null) {
      _extractFieldErrors(data, fieldErrors);
      final firstMessage = fieldErrors.values.isNotEmpty
          ? fieldErrors.values.first
          : '';
      return (message: firstMessage, fieldErrors: fieldErrors);
    }

    return (
      message: '',
      fieldErrors: fieldErrors,
    );
  }

  static void _extractFieldErrors(
    Map<String, dynamic> source,
    Map<String, String> target,
  ) {
    source.forEach((key, value) {
      if (key == 'status' || key == 'success') return;
      if (value is List && value.isNotEmpty) {
        target[key] = value.first.toString();
      } else if (value is String && value.isNotEmpty) {
        target[key] = value;
      }
    });
  }

  @override
  String toString() => message;
}
