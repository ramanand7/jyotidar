/// Jyotish Darshan API Service
///
/// Service layer that handles all API endpoint calls using Supabase backend.
/// This is a drop-in replacement for the previous Spring Boot / Dio implementation.
library;

import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'api_exceptions.dart';
import 'models/api_response_models.dart';

/// API Service for Jyotish Darshan Backend using Supabase
class JyotishApiService {
  static final _supabase = Supabase.instance.client;

  /// Date formatter for API requests (YYYY-MM-DD)
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  /// Format date for API
  String _formatDate(DateTime date) => _dateFormat.format(date);

  // ═══════════════════════════════════════════════════════════════════════════
  // GET /api/v1/daily-bundle (via Supabase RPC)
  // Returns panchang + all 12 rashifals for a date
  // ═══════════════════════════════════════════════════════════════════════════

  /// Fetch daily bundle (panchang + all rashifals) for a specific date
  ///
  /// [date] - The date to fetch data for
  /// [lat] - Latitude (optional, not used in Supabase)
  /// [lon] - Longitude (optional, not used in Supabase)
  ///
  /// Returns [ApiResponse<DailyBundleDTO>] with panchang and all 12 rashifals
  /// Throws [ApiException] on error
  Future<ApiResponse<DailyBundleDTO>> getDailyBundle({
    required DateTime date,
    double? lat,
    double? lon,
  }) async {
    try {
      final dateStr = _formatDate(date);

      // Call Supabase RPC function
      final result = await _supabase.rpc('get_daily_bundle', params: {'p_date': dateStr});

      if (result == null) {
        return ApiResponse<DailyBundleDTO>(
          success: false,
          code: 404,
          message: 'No data found for $dateStr',
          data: null,
          timestamp: DateTime.now().toUtc().toIso8601String(),
          dataHash: null,
        );
      }

      // Get the combined hash for caching
      final hashRow = await _supabase
          .from('daily_data_hash')
          .select('combined_hash')
          .eq('data_date', dateStr)
          .maybeSingle();

      final bundle = DailyBundleDTO.fromJson(result as Map<String, dynamic>);

      return ApiResponse<DailyBundleDTO>(
        success: true,
        code: 200,
        message: 'OK',
        data: bundle,
        timestamp: DateTime.now().toUtc().toIso8601String(),
        dataHash: hashRow?['combined_hash'] as String?,
      );
    } on PostgrestException catch (e) {
      throw ApiException(
        code: 404,
        message: e.message,
        httpStatusCode: 500,
      );
    } catch (e) {
      throw ApiException(
        code: -1,
        message: e.toString(),
        httpStatusCode: 500,
      );
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GET /api/v1/festivals (via Supabase RPC)
  // Returns all festivals for a given year
  // ═══════════════════════════════════════════════════════════════════════════

  /// Fetch all festivals for a year
  ///
  /// [year] - Year to fetch festivals for (2020-2040)
  ///
  /// Returns [ApiResponse<FestivalListDTO>] with all festivals for the year
  Future<ApiResponse<FestivalListDTO>> getFestivals({
    required int year,
  }) async {
    try {
      // Call Supabase RPC function
      final result = await _supabase.rpc('get_festivals_by_year', params: {'p_year': year});

      if (result == null) {
        return ApiResponse<FestivalListDTO>(
          success: false,
          code: 404,
          message: 'No festivals found for year $year',
          data: null,
          timestamp: DateTime.now().toUtc().toIso8601String(),
          dataHash: null,
        );
      }

      final festivalList = FestivalListDTO.fromJson(result as Map<String, dynamic>);

      if (festivalList.totalCount == 0) {
        return ApiResponse<FestivalListDTO>(
          success: false,
          code: 404,
          message: 'No festivals found for year $year',
          data: null,
          timestamp: DateTime.now().toUtc().toIso8601String(),
          dataHash: null,
        );
      }

      // Get festival year hash for cache validation
      String? dataHash;
      try {
        final hashRow = await _supabase
            .from('festival_year_hash')
            .select('data_hash')
            .eq('festival_year', year)
            .maybeSingle();
        dataHash = hashRow?['data_hash'] as String?;
      } catch (_) {
        // Hash fetch is non-critical
      }

      return ApiResponse<FestivalListDTO>(
        success: true,
        code: 200,
        message: 'OK',
        data: festivalList,
        timestamp: DateTime.now().toUtc().toIso8601String(),
        dataHash: dataHash,
      );
    } on PostgrestException catch (e) {
      throw ApiException(
        code: 500,
        message: e.message,
        httpStatusCode: 500,
      );
    } catch (e) {
      throw ApiException(
        code: -1,
        message: e.toString(),
        httpStatusCode: 500,
      );
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GET /calendar-day (via Supabase RPC)
  // Returns accurate panchang + festivals for a specific date
  // ═══════════════════════════════════════════════════════════════════════════

  /// Fetch panchang and festivals for a single calendar date.
  ///
  /// Returns [ApiResponse<CalendarDayDTO>] with panchang (from daily_panchang
  /// table) and same-day festivals. Returns success=false when no panchang
  /// row exists for that date (daily_panchang must be pre-seeded).
  Future<ApiResponse<CalendarDayDTO>> getCalendarDay({
    required DateTime date,
  }) async {
    try {
      final dateStr = _formatDate(date);
      final result =
          await _supabase.rpc('get_calendar_day', params: {'p_date': dateStr});

      if (result == null) {
        return ApiResponse<CalendarDayDTO>(
          success: false,
          code: 404,
          message: 'No panchang data for $dateStr',
          data: null,
          timestamp: DateTime.now().toUtc().toIso8601String(),
          dataHash: null,
        );
      }

      final dto = CalendarDayDTO.fromJson(result as Map<String, dynamic>);

      // If the panchang sub-object has no tithi the row doesn't exist in DB
      if (dto.panchang.tithi.isEmpty) {
        return ApiResponse<CalendarDayDTO>(
          success: false,
          code: 404,
          message: 'No panchang data for $dateStr',
          data: null,
          timestamp: DateTime.now().toUtc().toIso8601String(),
          dataHash: null,
        );
      }

      return ApiResponse<CalendarDayDTO>(
        success: true,
        code: 200,
        message: 'OK',
        data: dto,
        timestamp: DateTime.now().toUtc().toIso8601String(),
        dataHash: null,
      );
    } on PostgrestException catch (e) {
      throw ApiException(code: 500, message: e.message, httpStatusCode: 500);
    } catch (e) {
      throw ApiException(code: -1, message: e.toString(), httpStatusCode: 500);
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Health Check (no auth needed)
  // ═══════════════════════════════════════════════════════════════════════════

  /// Check if the API server is healthy
  /// Returns true if server is up, false otherwise
  Future<bool> healthCheck() async {
    try {
      final response = await _supabase.from('rashi_master').select('id').limit(1);
      return response.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}

