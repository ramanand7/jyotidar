/// Feature Flags Configuration
/// 
/// This file contains feature flags that control app behavior.
/// Change these values to enable/disable features at compile time.
/// 
/// NOTE: Changes require app rebuild to take effect.
library;

/// Feature flags for the Jyotish Darshan app
class FeatureFlags {
  FeatureFlags._();

  // ═══════════════════════════════════════════════════════════════════════════
  // DATA SOURCE CONFIGURATION
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Controls whether the app uses real API data or mock/static data.
  /// 
  /// Set to `true` to fetch data from the backend API server.
  /// Set to `false` to use hardcoded mock data (offline mode).
  /// 
  /// **Default:** `false` (uses mock data)
  /// 
  /// Before setting to `true`, ensure:
  /// - Backend server is running at the configured URL
  /// - API keys are properly configured in `api_config.dart`
  /// - Network connectivity is available
  /// 
  /// Example:
  /// ```dart
  /// // For development with local backend
  /// static const bool useApiData = true;
  /// 
  /// // For offline development or testing
  /// static const bool useApiData = false;
  /// ```
  static const bool useApiData = true;

  // ═══════════════════════════════════════════════════════════════════════════
  // DEBUG FLAGS
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Enable verbose API logging in debug mode
  /// Shows full request/response details in console
  static const bool enableApiLogging = true;

  /// Enable cache debug logging
  /// Shows cache hit/miss information
  static const bool enableCacheLogging = false;

  // ═══════════════════════════════════════════════════════════════════════════
  // FUTURE FEATURE FLAGS (placeholders)
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Enable push notifications
  static const bool enableNotifications = false;

  /// Enable analytics tracking
  static const bool enableAnalytics = false;

  /// Enable crash reporting
  static const bool enableCrashReporting = false;
}

