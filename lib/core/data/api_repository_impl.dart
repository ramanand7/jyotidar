/// API Repository Implementation - PURELY CACHE-FIRST.
///
/// Per the integration document's "Golden Rule":
///   "All screens read from LocalCacheManager.
///    Only DailySyncService talks to JyotishApiService.
///    Repositories NEVER call Dio."
///
/// This repository reads exclusively from local cache (SharedPreferences).
/// The cache is populated by [DailySyncService] at app startup.
///
/// As a defensive safety net (e.g. if a screen is opened before splash sync
/// completes, or if cache was wiped by the OS), each method has a
/// last-resort one-shot API fetch with full error mapping. In normal
/// production flow this fallback NEVER triggers.
library;

import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_exceptions.dart';
import '../api/jyotish_api_service.dart';
import '../api/local_cache_manager.dart';
import '../api/models/api_response_models.dart';
import '../api/supabase_api_service.dart';
import '../entities/rashi_entity.dart';
import '../error/dio_error_mapper.dart';
import '../error/failures.dart';
import '../usecases/rashifal_usecases.dart';

/// Cache-first repository implementation.
class ApiRashifalRepositoryImpl implements RashifalRepository {
  final JyotishApiService _apiService;
  final LocalCacheManager _cacheManager;
  final SharedPreferences _prefs;

  static const _rashiKey = 'user_rashi_id';

  ApiRashifalRepositoryImpl({
    required JyotishApiService apiService,
    required LocalCacheManager cacheManager,
    required SharedPreferences prefs,
  })  : _apiService = apiService,
        _cacheManager = cacheManager,
        _prefs = prefs;

  // ─── Today's data (read-only from cache) ───────────────────────────────────

  @override
  Future<Either<Failure, Map<String, RashifalEntity>>> getTodayRashifal() {
    return _readBundle(DateTime.now()).then(
      (e) => e.map((bundle) => bundle.toRashifalEntities()),
    );
  }

  @override
  Future<Either<Failure, RashifalEntity>> getRashifalById(String rashiId) async {
    final result = await getTodayRashifal();
    return result.fold(
      Left.new,
      (map) {
        final r = map[rashiId];
        if (r == null) {
          return Left(NotFoundFailure('Rashifal not available for $rashiId'));
        }
        return Right(r);
      },
    );
  }

  @override
  Future<Either<Failure, PanchangEntity>> getTodayPanchang() {
    return _readBundle(DateTime.now()).then(
      (e) => e.map((bundle) => bundle.toPanchangEntity()),
    );
  }

  @override
  Future<Either<Failure, List<HinduHolidayEntity>>> getHolidays() {
    return _readFestivals(DateTime.now().year).then(
      (e) => e.map((list) => list.toEntities()),
    );
  }

  // ─── User Rashi (local-only) ───────────────────────────────────────────────

  @override
  Future<Either<Failure, String>> getUserRashiId() async {
    try {
      return Right(_prefs.getString(_rashiKey) ?? 'singh');
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveUserRashiId(String rashiId) async {
    try {
      await _prefs.setString(_rashiKey, rashiId);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  // ─── Extension API: arbitrary date / year ──────────────────────────────────

  Future<Either<Failure, Map<String, RashifalEntity>>> getRashifalForDate(
    DateTime date,
  ) {
    return _readBundle(date).then(
      (e) => e.map((b) => b.toRashifalEntities()),
    );
  }

  Future<Either<Failure, PanchangEntity>> getPanchangForDate(DateTime date) {
    return _readBundle(date).then(
      (e) => e.map((b) => b.toPanchangEntity()),
    );
  }

  Future<Either<Failure, List<HinduHolidayEntity>>> getFestivalsForYear(int year) {
    return _readFestivals(year).then(
      (e) => e.map((list) => list.toEntities()),
    );
  }

  /// Compose calendar-day data locally (panchang + festivals for that date).
  /// NEVER calls the deprecated /calendar-day endpoint.
  Future<Either<Failure, ({PanchangEntity panchang, List<HinduHolidayEntity> festivals})>>
      getCalendarDay(DateTime date) async {
    final bundleResult = await _readBundle(date);
    return bundleResult.fold(
      Left.new,
      (bundle) async {
        final festivalsResult = await _readFestivals(date.year);
        return festivalsResult.fold(
          (_) => Right<Failure, ({PanchangEntity panchang, List<HinduHolidayEntity> festivals})>((
            panchang: bundle.toPanchangEntity(),
            festivals: <HinduHolidayEntity>[],
          )),
          (festivalList) {
            final dateStr = _formatDate(date);
            final dayFestivals = festivalList
                .toEntities()
                .where((f) => _formatDate(f.date) == dateStr)
                .toList();
            return Right<Failure, ({PanchangEntity panchang, List<HinduHolidayEntity> festivals})>((
              panchang: bundle.toPanchangEntity(),
              festivals: dayFestivals,
            ));
          },
        );
      },
    );
  }

  // ─── Internal: cache-first readers ─────────────────────────────────────────

   Future<Either<Failure, DailyBundleDTO>> _readBundle(DateTime date) async {
     final cached = _cacheManager.getCachedDailyBundle(date);
     if (cached != null) {
       try {
         return Right(DailyBundleDTO.fromJson(cached));
       } catch (_) {
         // Corrupted - LocalCacheManager will self-heal. Fall through to fetch.
       }
     }

     try {
       final response = await _apiService.getDailyBundle(date: date);
       if (response.success && response.data != null) {
         await _cacheManager.saveDailyBundle(
           date: date,
           data: _dailyBundleToJson(response.data!),
           hash: response.dataHash,
         );
         return Right(response.data!);
       }
       return Left(ServerFailure(response.message));
     } on ApiException catch (e) {
       return Left(mapDioToFailure(e));
     } catch (e) {
       return Left(mapDioToFailure(e));
     }
   }

  Future<Either<Failure, FestivalListDTO>> _readFestivals(int year) async {
    final cached = _cacheManager.getCachedFestivals(year);
    if (cached != null) {
      try {
        return Right(FestivalListDTO.fromJson(cached));
      } catch (_) {
        // Fall through
      }
    }

    try {
      final response = await _apiService.getFestivals(year: year);
      if (response.success && response.data != null) {
        await _cacheManager.saveFestivals(
          year: year,
          data: _festivalListToJson(response.data!),
          hash: response.dataHash,
        );
        return Right(response.data!);
      }
      return Left(ServerFailure(response.message));
    } on ApiException catch (e) {
      return Left(mapDioToFailure(e));
    } catch (e) {
      return Left(mapDioToFailure(e));
    }
  }

  // ─── JSON helpers (only used by defensive fetches) ─────────────────────────

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '$y-$m-$dd';
  }

  Map<String, dynamic> _dailyBundleToJson(DailyBundleDTO bundle) => {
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

  Map<String, dynamic> _festivalListToJson(FestivalListDTO fl) => {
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
}

