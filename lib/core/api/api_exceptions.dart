/// API Error Handling
/// 
/// Custom exceptions and error codes for API operations.
library;

/// API Error codes as defined in backend documentation
class ApiErrorCodes {
  ApiErrorCodes._();

  // 400 Bad Request errors
  static const int invalidDateFormat = 1001;
  static const int dateOutOfRange = 1002;
  static const int invalidRashiId = 1003;
  static const int invalidYear = 1004;
  static const int missingRequiredParam = 1005;
  static const int invalidCoordinates = 1006;

  // 401 Unauthorized errors
  static const int invalidApiKey = 2001;
  static const int apiKeyExpired = 2002;

  // 403 Forbidden errors
  static const int apiKeyDisabled = 2003;

  // 404 Not Found errors
  static const int noPanchangData = 3001;
  static const int noFestivalsData = 3002;

  // 429 Too Many Requests
  static const int rateLimitExceeded = 4001;

  // 500 Internal Server Error
  static const int internalServerError = 5001;
}

/// Base API Exception
class ApiException implements Exception {
  final int code;
  final String message;
  final int? httpStatusCode;
  final dynamic originalError;

  const ApiException({
    required this.code,
    required this.message,
    this.httpStatusCode,
    this.originalError,
  });

  @override
  String toString() => 'ApiException(code: $code, message: $message)';

  /// Check if error is due to network issues
  bool get isNetworkError => httpStatusCode == null || httpStatusCode! >= 500;

  /// Check if error is a client error (4xx)
  bool get isClientError =>
      httpStatusCode != null && httpStatusCode! >= 400 && httpStatusCode! < 500;

  /// Check if error is rate limit exceeded
  bool get isRateLimitError => code == ApiErrorCodes.rateLimitExceeded;

  /// Check if error is authentication related
  bool get isAuthError =>
      code == ApiErrorCodes.invalidApiKey ||
      code == ApiErrorCodes.apiKeyExpired ||
      code == ApiErrorCodes.apiKeyDisabled;

  /// Check if data is not available
  bool get isDataNotFound =>
      code == ApiErrorCodes.noPanchangData || code == ApiErrorCodes.noFestivalsData;

  /// Get user-friendly error message in Hindi
  String get userMessageHindi {
    switch (code) {
      case ApiErrorCodes.invalidDateFormat:
        return 'अमान्य तिथि प्रारूप';
      case ApiErrorCodes.dateOutOfRange:
        return 'तिथि सीमा से बाहर है';
      case ApiErrorCodes.invalidRashiId:
        return 'अमान्य राशि';
      case ApiErrorCodes.invalidYear:
        return 'अमान्य वर्ष';
      case ApiErrorCodes.missingRequiredParam:
        return 'आवश्यक पैरामीटर गायब है';
      case ApiErrorCodes.invalidCoordinates:
        return 'अमान्य निर्देशांक';
      case ApiErrorCodes.invalidApiKey:
      case ApiErrorCodes.apiKeyExpired:
      case ApiErrorCodes.apiKeyDisabled:
        return 'प्रमाणीकरण त्रुटि';
      case ApiErrorCodes.noPanchangData:
        return 'इस तिथि के लिए पंचांग उपलब्ध नहीं';
      case ApiErrorCodes.noFestivalsData:
        return 'इस वर्ष के लिए त्योहार उपलब्ध नहीं';
      case ApiErrorCodes.rateLimitExceeded:
        return 'कृपया कुछ समय बाद पुनः प्रयास करें';
      default:
        return 'कुछ गड़बड़ हुई है। कृपया पुनः प्रयास करें।';
    }
  }

  /// Get user-friendly error message in English
  String get userMessageEnglish {
    switch (code) {
      case ApiErrorCodes.invalidDateFormat:
        return 'Invalid date format';
      case ApiErrorCodes.dateOutOfRange:
        return 'Date is out of range';
      case ApiErrorCodes.invalidRashiId:
        return 'Invalid rashi';
      case ApiErrorCodes.invalidYear:
        return 'Invalid year';
      case ApiErrorCodes.missingRequiredParam:
        return 'Missing required parameter';
      case ApiErrorCodes.invalidCoordinates:
        return 'Invalid coordinates';
      case ApiErrorCodes.invalidApiKey:
      case ApiErrorCodes.apiKeyExpired:
      case ApiErrorCodes.apiKeyDisabled:
        return 'Authentication error';
      case ApiErrorCodes.noPanchangData:
        return 'No panchang data available for this date';
      case ApiErrorCodes.noFestivalsData:
        return 'No festivals data available for this year';
      case ApiErrorCodes.rateLimitExceeded:
        return 'Please try again later';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}

/// Network connection exception
class NetworkException extends ApiException {
  const NetworkException({String message = 'Network connection failed'})
      : super(
          code: -1,
          message: message,
          httpStatusCode: null,
        );

  @override
  String get userMessageHindi => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String get userMessageEnglish => 'No internet connection';
}

/// Timeout exception
class TimeoutException extends ApiException {
  const TimeoutException({String message = 'Request timed out'})
      : super(
          code: -2,
          message: message,
          httpStatusCode: 408,
        );

  @override
  String get userMessageHindi => 'अनुरोध का समय समाप्त हो गया';

  @override
  String get userMessageEnglish => 'Request timed out';
}

/// Parse exception when response parsing fails
class ParseException extends ApiException {
  const ParseException({String message = 'Failed to parse response'})
      : super(
          code: -3,
          message: message,
          httpStatusCode: null,
        );

  @override
  String get userMessageHindi => 'डेटा पढ़ने में त्रुटि';

  @override
  String get userMessageEnglish => 'Failed to parse data';
}

