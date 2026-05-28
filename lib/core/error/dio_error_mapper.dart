/// Exception → Failure mapper.
///
/// Converts low-level exceptions (ApiException, PostgrestException, etc.)
/// into the typed `Failure` hierarchy that UI / BLoC layers consume.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../api/api_exceptions.dart';
import 'failures.dart';

/// Convert any exception into a typed [Failure].
/// Safe for any caller — handles unknown exceptions and falls back to a generic
/// [ServerFailure] otherwise.
Failure mapDioToFailure(Object error) {
  // Handle Supabase PostgrestException
  if (error is PostgrestException) {
    return _fromPostgrestException(error);
  }

  // Handle our custom ApiException
  if (error is ApiException) {
    return _fromApiException(error);
  }

  return ServerFailure(error.toString());
}

Failure _fromPostgrestException(PostgrestException e) {
  final code = int.tryParse(e.code ?? '500') ?? 500;

  switch (code) {
    case 404:
      return NotFoundFailure(e.message);
    case 401:
    case 403:
      return AuthFailure(e.message);
    case 429:
      return RateLimitFailure(e.message);
    case 400:
      return ValidationFailure(e.message);
    default:
      return ServerFailure(e.message);
  }
}

Failure _fromApiException(ApiException e) {
  // Prefer the typed checks on ApiException itself
  if (e.isAuthError) {
    return AuthFailure(e.message, code: e.code);
  }
  if (e.isRateLimitError) {
    return RateLimitFailure(e.message);
  }
  if (e.isDataNotFound) {
    return NotFoundFailure(e.message, code: e.code);
  }
  if (e is NetworkException) {
    return NetworkFailure(e.message);
  }
  if (e is TimeoutException) {
    return TimeoutFailure(e.message);
  }
  return _fromHttpStatus(e.httpStatusCode, e.message, e.code);
}

Failure _fromHttpStatus(int? status, String message, int? code) {
  if (status == null) {
    return ServerFailure(message, code: code);
  }
  if (status == 400) return ValidationFailure(message, code: code);
  if (status == 401 || status == 403) return AuthFailure(message, code: code);
  if (status == 404) return NotFoundFailure(message, code: code);
  if (status == 429) return RateLimitFailure(message);
  if (status >= 500) return ServerFailure(message, code: code);
  return ServerFailure(message, code: code);
}

String _extractMessage(dynamic data) {
  if (data is Map && data['message'] is String) return data['message'] as String;
  return 'Server error';
}

int? _extractCode(dynamic data) {
  if (data is Map && data['code'] is int) return data['code'] as int;
  return null;
}

