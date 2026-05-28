/// Daily Sync Service - single daily API call orchestrator.
///
/// Implements the contract from the integration document:
///
///   App start
///     |
///     v
///   syncTodayIfNeeded()
///     |
///     +-- today's data already cached? -> return [DailySyncResult.fromCache]
///     |                                  (zero API calls)
///     |
///     +-- needs fetch
///           |
///           +-- success -> save -> evict old -> return [DailySyncResult.synced]
///           |
///           +-- network error + any recent cache exists ->
///           |       return [DailySyncResult.offlineWithStaleCache]
///           |
///           +-- network error + no cache at all ->
///                   return [DailySyncResult.failed]
///
/// Festivals are opportunistically synced on the same call (once per year).
library;

import 'package:flutter/foundation.dart';
import 'package:jyotish_darshan/core/api/supabase_api_service.dart';

import '../data/mock_data_repository.dart';
import '../entities/rashi_entity.dart';
import '../error/dio_error_mapper.dart';
import '../error/failures.dart';
import 'api_exceptions.dart';
import 'jyotish_api_service.dart';
import 'local_cache_manager.dart';
import 'models/api_response_models.dart';

/// Result of a sync attempt
enum DailySyncResult {
  /// Fresh data fetched from API and stored locally.
  synced,

  /// Today's data was already in local storage - no API call made.
  fromCache,

  /// API call failed AND no fallback cache exists. App cannot show data.
  failed,

  /// API call failed BUT we have recent cached data (yesterday or earlier).
  /// App should show this data with an "Offline" banner.
  offlineWithStaleCache,

  /// Backend returned 3001 - panchang not seeded for this date yet.
  /// App falls back to mock data and shows a "sample data" banner.
  usingMockFallback,
}

/// Daily Sync Service - single entry point for all API sync operations.
class DailySyncService {
  final JyotishApiService _api;
  final LocalCacheManager _cache;

  DailySyncService({
    required JyotishApiService api,
    required LocalCacheManager cache,
  })  : _api = api,
        _cache = cache;

  /// Last failure (if any) from the most recent sync attempt.
  Failure? lastFailure;

  /// Result of the most recent sync attempt. UI layers (e.g. home screen)
  /// can read this to decide whether to show an "Offline" banner.
  DailySyncResult? lastResult;

  /// Call this on every app startup.
  ///
  /// - If today's data is already in local storage -> returns [fromCache]
  ///   instantly (zero API calls).
  /// - Otherwise calls /api/v1/daily-bundle exactly once and stores the result.
  /// - Opportunistically refreshes festivals if this year's data is missing.
  /// - Garbage-collects bundles older than 7 days on success.
  Future<DailySyncResult> syncTodayIfNeeded() async {
    lastFailure = null;
    final today = DateTime.now();

    // Fast path: already have today's data
    if (_cache.hasTodayData()) {
      debugPrint('[DailySyncService] today bundle cached - 0 API calls');
      await _maybeRefreshFestivals(today.year);
      return _setResult(DailySyncResult.fromCache);
    }

    debugPrint('[DailySyncService] fetching /daily-bundle for $today');

    try {
      final response = await _api.getDailyBundle(date: today);

      if (response.success && response.data != null) {
        await _cache.saveDailyBundle(
          date: today,
          data: _bundleToJson(response.data!),
          hash: response.dataHash,
        );
        await _maybeRefreshFestivals(today.year);
        await _cache.evictOldBundles(keepDays: 7);
        debugPrint('[DailySyncService] synced - daily-bundle saved locally');
        return _setResult(DailySyncResult.synced);
      }

      // Backend returned success:false (e.g. code 3001 - no panchang data)
      lastFailure = ServerFailure(response.message);
      return _setResult(_failOrStale());
    } on ApiException catch (e) {
      lastFailure = mapDioToFailure(e);
      debugPrint('[DailySyncService] ApiException: ${e.message}');

      // 3001 = No panchang data for date (backend DB not seeded yet)
      // Fall back to mock data so the app is still usable.
      if (lastFailure is NotFoundFailure) {
        debugPrint('[DailySyncService] backend has no data for today - using mock fallback');
        await _saveMockDataToCache(today);
        await _maybeRefreshFestivals(today.year);
        return _setResult(DailySyncResult.usingMockFallback);
      }

      return _setResult(_failOrStale());
    } catch (e) {
      lastFailure = mapDioToFailure(e);
      debugPrint('[DailySyncService] error: $e');
      return _setResult(_failOrStale());
    }
  }

  /// Force a re-fetch even if today's data is already cached.
  /// Used by pull-to-refresh.
  Future<DailySyncResult> forceSync() async {
    lastFailure = null;
    final today = DateTime.now();
    debugPrint('[DailySyncService] force sync requested');

    try {
      final response = await _api.getDailyBundle(date: today);

      if (response.success && response.data != null) {
        await _cache.saveDailyBundle(
          date: today,
          data: _bundleToJson(response.data!),
          hash: response.dataHash,
        );
        await _maybeRefreshFestivals(today.year, force: true);
        await _cache.evictOldBundles(keepDays: 7);
        debugPrint('[DailySyncService] force sync complete');
        return _setResult(DailySyncResult.synced);
      }

      lastFailure = ServerFailure(response.message);
      return _setResult(_failOrStale());
    } catch (e) {
      lastFailure = mapDioToFailure(e);
      if (lastFailure is NotFoundFailure) {
        await _saveMockDataToCache(today);
        return _setResult(DailySyncResult.usingMockFallback);
      }
      debugPrint('[DailySyncService] force sync failed: $e');
      return _setResult(_failOrStale());
    }
  }

  DailySyncResult _setResult(DailySyncResult r) {
    lastResult = r;
    return r;
  }

  /// Decide between [failed] vs [offlineWithStaleCache] based on whether we
  /// have any usable cache to fall back to.
  DailySyncResult _failOrStale() {
    final today = DateTime.now();
    if (_cache.getCachedDailyBundle(today) != null ||
        _cache.hasAnyRecentBundle(lookbackDays: 7)) {
      return DailySyncResult.offlineWithStaleCache;
    }
    return DailySyncResult.failed;
  }

  /// Refresh this year's festivals if not already cached. Silent on errors.
  Future<void> _maybeRefreshFestivals(int year, {bool force = false}) async {
    if (!force && _cache.hasFestivalDataForYear(year)) return;

    try {
      debugPrint('[DailySyncService] fetching /festivals?year=$year');
      final response = await _api.getFestivals(year: year);

      if (response.success && response.data != null) {
        await _cache.saveFestivals(
          year: year,
          data: _festivalsToJson(response.data!),
          hash: response.dataHash,
        );
        debugPrint('[DailySyncService] festivals for $year saved');
      }
    } catch (e) {
      // Silent - daily bundle is the priority. Festivals retry tomorrow.
      debugPrint('[DailySyncService] festivals fetch failed (non-fatal): $e');
    }
  }

  /// Seeds the local cache with mock/sample data when the backend has no
  /// panchang data seeded yet (HTTP 404, error code 3001).
  /// This keeps the app fully usable during early development.
  Future<void> _saveMockDataToCache(DateTime date) async {
    try {
      final panchang = MockDataRepository.getTodayPanchang();
      final rashifal = MockDataRepository.getTodayRashifal();

      final dateStr = '${date.year.toString().padLeft(4, '0')}'
          '-${date.month.toString().padLeft(2, '0')}'
          '-${date.day.toString().padLeft(2, '0')}';

      final mockBundle = {
        'date': dateStr,
        'panchang': _panchangEntityToJson(panchang),
        'rashifal': rashifal.map(
          (key, value) => MapEntry(key, _rashifalEntityToJson(value)),
        ),
      };

      await _cache.saveDailyBundle(
        date: date,
        data: mockBundle,
        hash: 'mock_data',
      );
      debugPrint('[DailySyncService] mock data saved to cache for $dateStr');
    } catch (e) {
      debugPrint('[DailySyncService] failed to save mock data: $e');
    }
  }

  // JSON Serialisation Helpers

  Map<String, dynamic> _bundleToJson(DailyBundleDTO bundle) => {
        'date': bundle.date,
        'panchang': _panchangToJson(bundle.panchang),
        'rashifal': bundle.rashifal
            .map((key, value) => MapEntry(key, _rashifalToJson(value))),
      };

  Map<String, dynamic> _panchangToJson(PanchangDTO p) => {
        'tithiIndex': p.tithiIndex,
        'tithi': p.tithi,
        'tithiHindi': p.tithiHindi,
        'nakshatraIndex': p.nakshatraIndex,
        'nakshatra': p.nakshatra,
        'nakshatraHindi': p.nakshatraHindi,
        'yogaIndex': p.yogaIndex,
        'yoga': p.yoga,
        'yogaHindi': p.yogaHindi,
        'karanaIndex': p.karanaIndex,
        'karana': p.karana,
        'karanaHindi': p.karanaHindi,
        'paksha': p.paksha,
        'pakshaHindi': p.pakshaHindi,
        'varaIndex': p.varaIndex,
        'vara': p.vara,
        'varaHindi': p.varaHindi,
        'hinduMonthIndex': p.hinduMonthIndex,
        'hinduMonth': p.hinduMonth,
        'hinduMonthHindi': p.hinduMonthHindi,
        'sunrise': p.sunrise,
        'sunset': p.sunset,
        'moonrise': p.moonrise,
        'moonset': p.moonset,
        'rahuKaal': p.rahuKaal,
        'gulikaKaal': p.gulikaKaal,
        'yamagandam': p.yamagandam,
        'auspiciousTime': p.auspiciousTime,
        'inauspiciousTime': p.inauspiciousTime,
        'vikramSamvat': p.vikramSamvat,
        'shakaSamvat': p.shakaSamvat,
      };

  Map<String, dynamic> _rashifalToJson(RashifalDTO r) => {
        'rashiId': r.rashiId,
        'titleHindi': r.titleHindi,
        'titleEnglish': r.titleEnglish,
        'predictionHindi': r.predictionHindi,
        'predictionEnglish': r.predictionEnglish,
        'luckyNumber': r.luckyNumber,
        'luckyColor': r.luckyColor,
        'luckyColorHindi': r.luckyColorHindi,
        'compatibleRashi': r.compatibleRashi,
        'scores': {
          'health': r.scores.health,
          'love': r.scores.love,
          'career': r.scores.career,
          'finance': r.scores.finance,
          'family': r.scores.family,
          'overall': r.scores.overall,
        },
        'tipsHindi': r.tipsHindi,
        'tipsEnglish': r.tipsEnglish,
        'remedyHindi': r.remedyHindi,
        'remedyEnglish': r.remedyEnglish,
      };

  Map<String, dynamic> _festivalsToJson(FestivalListDTO fl) => {
        'year': fl.year,
        'totalCount': fl.totalCount,
        'festivals': fl.festivals
            .map((f) => {
                  'id': f.id,
                  'date': f.date,
                  'nameHindi': f.nameHindi,
                  'nameEnglish': f.nameEnglish,
                  'descriptionHindi': f.descriptionHindi,
                  'descriptionEnglish': f.descriptionEnglish,
                  'type': f.type,
                  'emoji': f.emoji,
                  'isGazettedHoliday': f.isGazettedHoliday,
                  'isMajor': f.isMajor,
                  'region': f.region,
                })
            .toList(),
      };

  // Convert PanchangEntity (mock) -> JSON matching PanchangDTO shape
  Map<String, dynamic> _panchangEntityToJson(PanchangEntity p) => {
        'tithiIndex': 1,
        'tithi': p.tithi,
        'tithiHindi': p.tithiHindi,
        'nakshatraIndex': 1,
        'nakshatra': p.nakshatra,
        'nakshatraHindi': p.nakshatraHindi,
        'yogaIndex': 1,
        'yoga': p.yoga,
        'yogaHindi': p.yogaHindi,
        'karanaIndex': 1,
        'karana': p.karana,
        'karanaHindi': p.karanaHindi,
        'paksha': p.paksha,
        'pakshaHindi': p.pakshaHindi,
        'varaIndex': 0,
        'vara': p.vara,
        'varaHindi': p.varaHindi,
        'hinduMonthIndex': 1,
        'hinduMonth': p.month,
        'hinduMonthHindi': p.monthHindi,
        'sunrise': p.sunriseTime,
        'sunset': p.sunsetTime,
        'moonrise': null,
        'moonset': null,
        'rahuKaal': p.rahuKaalam,
        'gulikaKaal': p.gulikaKaalam,
        'yamagandam': p.yamagandam,
        'auspiciousTime': p.auspiciousTime,
        'inauspiciousTime': p.inauspiciousTime,
        'vikramSamvat': 2083,
        'shakaSamvat': 1948,
      };

  // Convert RashifalEntity (mock) -> JSON matching RashifalDTO shape
  Map<String, dynamic> _rashifalEntityToJson(RashifalEntity r) => {
        'rashiId': r.rashiId,
        'titleHindi': r.titleHindi,
        'titleEnglish': r.titleEnglish,
        'predictionHindi': r.predictionHindi,
        'predictionEnglish': r.predictionEnglish,
        'luckyNumber': r.luckyNumber,
        'luckyColor': r.luckyColor,
        'luckyColorHindi': r.luckyColorHindi,
        'compatibleRashi': r.compatibleRashi,
        'scores': {
          'health': r.scores.health,
          'love': r.scores.love,
          'career': r.scores.career,
          'finance': r.scores.finance,
          'family': r.scores.family,
          'overall': r.scores.overall,
        },
        'tipsHindi': r.tipsHindi,
        'tipsEnglish': r.tipsEnglish,
        'remedyHindi': r.remedyHindi,
        'remedyEnglish': r.remedyEnglish,
      };
}

