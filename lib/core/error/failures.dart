/// Typed Failure hierarchy for clean error handling across all repositories.
///
/// Every repository method returns `Either<Failure, T>`. UI layers pattern-match
/// on the concrete failure type to render appropriate messages.
library;

/// Base sealed failure class — all repository errors inherit from this.
abstract class Failure {
  final String message;
  final int? code;
  const Failure(this.message, {this.code});

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

// ─── Network / IO failures ────────────────────────────────────────────────────

/// Device has no internet connection or DNS lookup failed.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Request timed out (connect / receive / send).
class TimeoutFailure extends Failure {
  const TimeoutFailure(super.message);
}

// ─── Server failures ──────────────────────────────────────────────────────────

/// Generic 5xx or unknown server error.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

// ─── Auth failures ────────────────────────────────────────────────────────────

/// 401 / 403 — invalid, expired or disabled API key.
class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

// ─── Client / validation failures ─────────────────────────────────────────────

/// 400 — request was malformed or contained invalid params.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

/// 404 — resource not found (e.g. no panchang for that date).
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.code});
}

/// 429 — rate limited by the backend.
class RateLimitFailure extends Failure {
  const RateLimitFailure(super.message) : super(code: 4001);
}

// ─── Local cache failures ─────────────────────────────────────────────────────

/// SharedPreferences read / write / parse error.
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Cache miss — no data was stored locally for this key.
/// Distinct from CacheFailure (which is a corruption/IO error).
class CacheMissFailure extends Failure {
  const CacheMissFailure(super.message);
}

