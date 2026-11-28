/// A request that failed, carrying the API's own explanation.
///
/// The API answers every error as
/// `{ "error": { "code", "message", "details": [{ "message", "field"? }], "requestId" } }`,
/// with `message` already in the language the app asked for
/// (`Accept-Language`). [code] is the stable part to branch on.
class ApiError implements Exception {
  const ApiError({
    required this.status,
    required this.code,
    required this.message,
    this.details = const [],
    this.requestId,
  });

  /// No answer at all: no connection, a timeout, a DNS failure. The app shows
  /// its own words for this, since the server said nothing.
  const ApiError.network(this.message)
      : status = 0,
        code = networkCode,
        details = const [],
        requestId = null;

  static const networkCode = 'NETWORK';

  /// The HTTP status; 0 when the server never answered.
  final int status;

  /// The API's error code (`UNAUTHENTICATED`, `VALIDATION_FAILED`, …), or
  /// [networkCode].
  final String code;

  /// The API's sentence, in the language asked for.
  final String message;

  /// One line per problem, for a form that failed validation.
  final List<String> details;

  /// Quote it when reporting a problem: it finds the request in the logs.
  final String? requestId;

  /// The session is gone; the app should show sign-in.
  bool get isAuthError => code == 'UNAUTHENTICATED';

  bool get isNetwork => code == networkCode;

  /// Builds the error from a response body, whatever shape it turned out to be.
  factory ApiError.fromBody(int status, Object? body) {
    final error = body is Map ? body['error'] : null;
    if (error is! Map) {
      return ApiError(status: status, code: _codeFor(status), message: 'Request failed ($status)');
    }
    final details = error['details'];
    return ApiError(
      status: status,
      code: error['code'] is String ? error['code'] as String : _codeFor(status),
      message: error['message'] is String ? error['message'] as String : 'Request failed ($status)',
      details: details is List
          ? [
              for (final d in details)
                if (d is Map && d['message'] is String) d['message'] as String,
            ]
          : const [],
      requestId: error['requestId'] is String ? error['requestId'] as String : null,
    );
  }

  /// The API's own codes (`API_ERROR_CODES` in `@edu/contracts`), for a body
  /// that did not say — a proxy's error page, say.
  static String _codeFor(int status) => switch (status) {
        400 => 'VALIDATION_FAILED',
        401 => 'UNAUTHENTICATED',
        403 => 'FORBIDDEN',
        404 => 'NOT_FOUND',
        409 => 'CONFLICT',
        413 => 'PAYLOAD_TOO_LARGE',
        422 => 'UNPROCESSABLE',
        429 => 'RATE_LIMITED',
        502 || 503 || 504 => 'UPSTREAM_UNAVAILABLE',
        _ => 'INTERNAL',
      };

  @override
  String toString() => 'ApiError($status $code: $message)';
}
