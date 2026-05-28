/// API Configuration for Jyotish Darshan Backend
/// 
/// Contains base URL, API keys, headers configuration and environment settings.
library;

import 'dart:io';
import 'package:flutter/foundation.dart';

/// Environment enum for different deployment targets
enum ApiEnvironment {
  development,
  staging,
  production,
}

/// API Configuration class with all endpoint and header configurations
class ApiConfig {
  ApiConfig._();

  /// Current environment (change for different builds)
  static const ApiEnvironment environment = ApiEnvironment.development;

  /// Base URLs for different environments
  /// Note: For Android emulator, use 10.0.2.2 instead of localhost
  /// For iOS simulator, use localhost or 127.0.0.1
  static String get _developmentUrl {
    // Android emulator routes 10.0.2.2 to the host machine's localhost.
    // iOS simulator can use localhost directly.
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static final Map<ApiEnvironment, String> _baseUrls = {
    ApiEnvironment.development: _developmentUrl,
    ApiEnvironment.staging: 'https://staging-api.jyotishdarshan.com',
    ApiEnvironment.production: 'https://api.jyotishdarshan.com',
  };

  /// Get the current base URL based on environment
  static String get baseUrl => _baseUrls[environment]!;

  /// API version prefix
  static const String apiVersion = '/api/v1';

  /// Full API base URL
  static String get apiBaseUrl => '$baseUrl$apiVersion';

  /// API Keys for different environments
  static const Map<ApiEnvironment, String> _apiKeys = {
    ApiEnvironment.development: 'jd_dev_key',
    ApiEnvironment.staging: 'jd_staging_key',
    ApiEnvironment.production: 'jd_prod_android_key', // or jd_prod_ios_key
  };

  /// Get the current API key
  static String get apiKey => _apiKeys[environment]!;

  /// Connection timeout in milliseconds
  static const int connectionTimeout = 30000;

  /// Receive timeout in milliseconds
  static const int receiveTimeout = 30000;

  /// Send timeout in milliseconds
  static const int sendTimeout = 30000;

  /// Default coordinates (New Delhi, India)
  static const double defaultLatitude = 28.6139;
  static const double defaultLongitude = 77.2090;

  /// Get platform string
  static String get platform {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'unknown';
  }

  /// App version
  static const String appVersion = '1.0.0';
}

/// API Endpoints
class ApiEndpoints {
  ApiEndpoints._();

  /// GET /api/v1/daily-bundle - Returns panchang + all 12 rashifals for a date
  static const String dailyBundle = '/daily-bundle';

  /// GET /api/v1/data-check - Check if server data has changed
  static const String dataCheck = '/data-check';

  /// GET /api/v1/festivals - Returns all festivals for a given year
  static const String festivals = '/festivals';

  /// GET /api/v1/festivals-check - Check if festival data has changed
  static const String festivalsCheck = '/festivals-check';

  /// GET /api/v1/calendar-day - Returns panchang + festivals for a specific date
  static const String calendarDay = '/calendar-day';

  /// Health check endpoint (no auth needed)
  static const String healthCheck = '/actuator/health';
}

/// Required headers for API calls
class ApiHeaders {
  ApiHeaders._();

  static const String apiKey = 'X-Api-Key';
  static const String deviceId = 'X-Device-Id';
  static const String appVersion = 'X-App-Version';
  static const String platform = 'X-Platform';
  static const String contentType = 'Content-Type';
  static const String accept = 'Accept';
}

