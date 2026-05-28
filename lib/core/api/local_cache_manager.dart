/// Local Cache Manager
/// 
/// Manages local caching of API data using SharedPreferences for simple key-value storage.
/// Implements cache expiration and hash-based validation.
library;

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

/// Cache keys
class CacheKeys {
  CacheKeys._();

  // Daily bundle cache
  static String dailyBundle(String date) => 'cache_daily_bundle_$date';
  static String dailyBundleHash(String date) => 'cache_daily_bundle_hash_$date';
  static String dailyBundleTimestamp(String date) => 'cache_daily_bundle_ts_$date';

  // Festival cache
  static String festivals(int year) => 'cache_festivals_$year';
  static String festivalsHash(int year) => 'cache_festivals_hash_$year';
  static String festivalsTimestamp(int year) => 'cache_festivals_ts_$year';

  // Calendar day cache
  static String calendarDay(String date) => 'cache_calendar_day_$date';
  static String calendarDayTimestamp(String date) => 'cache_calendar_day_ts_$date';

  // Last sync timestamps
  static const String lastDailySyncDate = 'last_daily_sync_date';
  static const String lastDailyHash = 'last_daily_hash';
  static const String lastDataCheckTimestamp = 'last_data_check_timestamp';
  static const String lastFestivalSyncYear = 'last_festival_sync_year';
  static const String lastFestivalHash = 'last_festival_hash';
}

/// Cache configuration
class CacheConfig {
  CacheConfig._();

  /// Daily bundle cache duration — valid for the entire calendar day
  static const Duration dailyBundleCacheDuration = Duration(hours: 23);

  /// Festival cache duration — valid for the entire year (call once per year)
  static const Duration festivalCacheDuration = Duration(days: 365);

  /// Calendar day cache duration — same as daily bundle
  static const Duration calendarDayCacheDuration = Duration(hours: 23);

  /// Data check cooldown (kept for legacy, not used in single-call strategy)
  static const Duration dataCheckCooldown = Duration(minutes: 5);
}

/// Local Cache Manager for API data
class LocalCacheManager {
  final SharedPreferences _prefs;
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  LocalCacheManager(this._prefs);

  // ═══════════════════════════════════════════════════════════════════════════
  // Daily Bundle Cache
  // ═══════════════════════════════════════════════════════════════════════════

  /// Save daily bundle to cache
  Future<void> saveDailyBundle({
    required DateTime date,
    required Map<String, dynamic> data,
    String? hash,
  }) async {
    final dateStr = _dateFormat.format(date);
    await _prefs.setString(CacheKeys.dailyBundle(dateStr), jsonEncode(data));
    await _prefs.setInt(
      CacheKeys.dailyBundleTimestamp(dateStr),
      DateTime.now().millisecondsSinceEpoch,
    );
    if (hash != null) {
      await _prefs.setString(CacheKeys.dailyBundleHash(dateStr), hash);
      await _prefs.setString(CacheKeys.lastDailyHash, hash);
    }
    await _prefs.setString(CacheKeys.lastDailySyncDate, dateStr);
  }

  /// Get cached daily bundle
  Map<String, dynamic>? getCachedDailyBundle(DateTime date) {
    final dateStr = _dateFormat.format(date);
    final cached = _prefs.getString(CacheKeys.dailyBundle(dateStr));
    if (cached == null) return null;

    try {
      return jsonDecode(cached) as Map<String, dynamic>;
    } catch (e) {
      // Self-heal: corrupted JSON — evict the key so next sync writes fresh data
      _prefs.remove(CacheKeys.dailyBundle(dateStr));
      _prefs.remove(CacheKeys.dailyBundleHash(dateStr));
      _prefs.remove(CacheKeys.dailyBundleTimestamp(dateStr));
      return null;
    }
  }

  /// Check if daily bundle cache is valid (exists and not expired)
  bool isDailyBundleCacheValid(DateTime date) {
    final dateStr = _dateFormat.format(date);
    final timestamp = _prefs.getInt(CacheKeys.dailyBundleTimestamp(dateStr));
    if (timestamp == null) return false;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateTime.now().difference(cacheTime) < CacheConfig.dailyBundleCacheDuration;
  }

  /// Get cached daily bundle hash
  String? getDailyBundleHash(DateTime date) {
    final dateStr = _dateFormat.format(date);
    return _prefs.getString(CacheKeys.dailyBundleHash(dateStr));
  }

  /// Get last synced daily hash
  String? getLastDailyHash() => _prefs.getString(CacheKeys.lastDailyHash);

  // ═══════════════════════════════════════════════════════════════════════════
  // Festival Cache
  // ═══════════════════════════════════════════════════════════════════════════

  /// Save festivals to cache
  Future<void> saveFestivals({
    required int year,
    required Map<String, dynamic> data,
    String? hash,
  }) async {
    await _prefs.setString(CacheKeys.festivals(year), jsonEncode(data));
    await _prefs.setInt(
      CacheKeys.festivalsTimestamp(year),
      DateTime.now().millisecondsSinceEpoch,
    );
    if (hash != null) {
      await _prefs.setString(CacheKeys.festivalsHash(year), hash);
      await _prefs.setString(CacheKeys.lastFestivalHash, hash);
    }
    await _prefs.setInt(CacheKeys.lastFestivalSyncYear, year);
  }

  /// Get cached festivals
  Map<String, dynamic>? getCachedFestivals(int year) {
    final cached = _prefs.getString(CacheKeys.festivals(year));
    if (cached == null) return null;

    try {
      return jsonDecode(cached) as Map<String, dynamic>;
    } catch (e) {
      // Self-heal corrupted cache
      _prefs.remove(CacheKeys.festivals(year));
      _prefs.remove(CacheKeys.festivalsHash(year));
      _prefs.remove(CacheKeys.festivalsTimestamp(year));
      return null;
    }
  }

  /// Check if festival cache is valid
  bool isFestivalCacheValid(int year) {
    final timestamp = _prefs.getInt(CacheKeys.festivalsTimestamp(year));
    if (timestamp == null) return false;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateTime.now().difference(cacheTime) < CacheConfig.festivalCacheDuration;
  }

  /// Get cached festival hash
  String? getFestivalHash(int year) {
    return _prefs.getString(CacheKeys.festivalsHash(year));
  }

  /// Get last synced festival hash
  String? getLastFestivalHash() => _prefs.getString(CacheKeys.lastFestivalHash);

  // ═══════════════════════════════════════════════════════════════════════════
  // Calendar Day Cache
  // ═══════════════════════════════════════════════════════════════════════════

  /// Save calendar day to cache
  Future<void> saveCalendarDay({
    required DateTime date,
    required Map<String, dynamic> data,
  }) async {
    final dateStr = _dateFormat.format(date);
    await _prefs.setString(CacheKeys.calendarDay(dateStr), jsonEncode(data));
    await _prefs.setInt(
      CacheKeys.calendarDayTimestamp(dateStr),
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Get cached calendar day
  Map<String, dynamic>? getCachedCalendarDay(DateTime date) {
    final dateStr = _dateFormat.format(date);
    final cached = _prefs.getString(CacheKeys.calendarDay(dateStr));
    if (cached == null) return null;
    
    try {
      return jsonDecode(cached) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Check if calendar day cache is valid
  bool isCalendarDayCacheValid(DateTime date) {
    final dateStr = _dateFormat.format(date);
    final timestamp = _prefs.getInt(CacheKeys.calendarDayTimestamp(dateStr));
    if (timestamp == null) return false;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateTime.now().difference(cacheTime) < CacheConfig.calendarDayCacheDuration;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Single Daily-Call Helpers
  // ═══════════════════════════════════════════════════════════════════════════

  /// Returns true if today's daily-bundle data is already stored locally.
  /// Uses exact calendar-date comparison, not duration-based.
  /// This is the primary guard for the single-daily-call strategy.
  bool hasTodayData() {
    final lastSyncDate = _prefs.getString(CacheKeys.lastDailySyncDate);
    if (lastSyncDate == null) return false;
    final today = _dateFormat.format(DateTime.now());
    if (lastSyncDate != today) return false;
    // Also verify the actual bundle data exists (defensive against partial writes)
    return _prefs.containsKey(CacheKeys.dailyBundle(today));
  }

  /// Returns the date string (YYYY-MM-DD) of the most recent successful sync,
  /// or null if no sync has ever happened. Used by lifecycle observers to
  /// detect day-rollover.
  String? getLastDailySyncDate() => _prefs.getString(CacheKeys.lastDailySyncDate);

  /// Returns true if festival data for [year] is already stored locally.
  /// Uses exact year comparison — call /festivals once per year per device.
  bool hasFestivalDataForYear(int year) {
    final lastSyncYear = _prefs.getInt(CacheKeys.lastFestivalSyncYear);
    if (lastSyncYear == null) return false;
    if (lastSyncYear != year) return false;
    // Also verify the data actually exists
    return _prefs.getString(CacheKeys.festivals(year)) != null;
  }

  /// Returns true if a daily bundle exists for any of the past [lookbackDays]
  /// days (excluding today). Used to detect "offline with stale cache" scenario
  /// — when today's sync fails but yesterday's data is still usable.
  bool hasAnyRecentBundle({int lookbackDays = 7}) {
    final today = DateTime.now();
    for (int i = 1; i <= lookbackDays; i++) {
      final date = today.subtract(Duration(days: i));
      if (_prefs.containsKey(CacheKeys.dailyBundle(_dateFormat.format(date)))) {
        return true;
      }
    }
    return false;
  }

  /// Garbage-collect daily-bundle entries older than [keepDays].
  /// Called automatically after a successful daily sync.
  Future<void> evictOldBundles({int keepDays = 7}) async {
    final cutoff = DateTime.now().subtract(Duration(days: keepDays));
    final keys = _prefs.getKeys().toList(); // copy to avoid concurrent mod
    for (final key in keys) {
      // Match: cache_daily_bundle_YYYY-MM-DD,
      //        cache_daily_bundle_hash_YYYY-MM-DD,
      //        cache_daily_bundle_ts_YYYY-MM-DD,
      //        cache_calendar_day_YYYY-MM-DD,
      //        cache_calendar_day_ts_YYYY-MM-DD
      if (!key.startsWith('cache_daily_bundle_') &&
          !key.startsWith('cache_calendar_day_')) {
        continue;
      }
      // Extract date suffix (last 10 chars should be YYYY-MM-DD)
      if (key.length < 10) continue;
      final dateStr = key.substring(key.length - 10);
      try {
        final keyDate = DateTime.parse(dateStr);
        if (keyDate.isBefore(cutoff)) {
          await _prefs.remove(key);
        }
      } catch (_) {
        // Skip malformed keys silently
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Data Check Cooldown
  // ═══════════════════════════════════════════════════════════════════════════

  /// Check if we should perform a data-check API call
  bool shouldCheckForUpdates() {
    final lastCheck = _prefs.getInt(CacheKeys.lastDataCheckTimestamp);
    if (lastCheck == null) return true;

    final lastCheckTime = DateTime.fromMillisecondsSinceEpoch(lastCheck);
    return DateTime.now().difference(lastCheckTime) > CacheConfig.dataCheckCooldown;
  }

  /// Update last data check timestamp
  Future<void> updateDataCheckTimestamp() async {
    await _prefs.setInt(
      CacheKeys.lastDataCheckTimestamp,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Clear Cache
  // ═══════════════════════════════════════════════════════════════════════════

  /// Clear all cached data
  Future<void> clearAllCache() async {
    final keys = _prefs.getKeys().where((key) => key.startsWith('cache_'));
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  /// Clear daily bundle cache for a specific date
  Future<void> clearDailyBundleCache(DateTime date) async {
    final dateStr = _dateFormat.format(date);
    await _prefs.remove(CacheKeys.dailyBundle(dateStr));
    await _prefs.remove(CacheKeys.dailyBundleHash(dateStr));
    await _prefs.remove(CacheKeys.dailyBundleTimestamp(dateStr));
  }

  /// Clear festival cache for a specific year
  Future<void> clearFestivalCache(int year) async {
    await _prefs.remove(CacheKeys.festivals(year));
    await _prefs.remove(CacheKeys.festivalsHash(year));
    await _prefs.remove(CacheKeys.festivalsTimestamp(year));
  }
}

