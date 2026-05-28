/// API Response Models
/// 
/// DTOs for parsing API responses from the Jyotish Darshan backend.
library;

import '../../entities/rashi_entity.dart';

/// Standard API response envelope wrapper
class ApiResponse<T> {
  final bool success;
  final int code;
  final String message;
  final T? data;
  final String timestamp;
  final String? dataHash;

  const ApiResponse({
    required this.success,
    required this.code,
    required this.message,
    this.data,
    required this.timestamp,
    this.dataHash,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>)? fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      code: json['code'] as int? ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'] as Map<String, dynamic>)
          : null,
      timestamp: json['timestamp'] as String? ?? '',
      dataHash: json['dataHash'] as String?,
    );
  }
}

/// Panchang DTO from API
class PanchangDTO {
  final int tithiIndex;
  final String tithi;
  final String tithiHindi;
  final int nakshatraIndex;
  final String nakshatra;
  final String nakshatraHindi;
  final int yogaIndex;
  final String yoga;
  final String yogaHindi;
  final int karanaIndex;
  final String karana;
  final String karanaHindi;
  final String paksha;
  final String pakshaHindi;
  final int varaIndex;
  final String vara;
  final String varaHindi;
  final int hinduMonthIndex;
  final String hinduMonth;
  final String hinduMonthHindi;
  final String sunrise;
  final String sunset;
  final String? moonrise;
  final String? moonset;
  final String rahuKaal;
  final String gulikaKaal;
  final String yamagandam;
  final String auspiciousTime;
  final String? inauspiciousTime;
  final int vikramSamvat;
  final int shakaSamvat;

  const PanchangDTO({
    required this.tithiIndex,
    required this.tithi,
    required this.tithiHindi,
    required this.nakshatraIndex,
    required this.nakshatra,
    required this.nakshatraHindi,
    required this.yogaIndex,
    required this.yoga,
    required this.yogaHindi,
    required this.karanaIndex,
    required this.karana,
    required this.karanaHindi,
    required this.paksha,
    required this.pakshaHindi,
    required this.varaIndex,
    required this.vara,
    required this.varaHindi,
    required this.hinduMonthIndex,
    required this.hinduMonth,
    required this.hinduMonthHindi,
    required this.sunrise,
    required this.sunset,
    this.moonrise,
    this.moonset,
    required this.rahuKaal,
    required this.gulikaKaal,
    required this.yamagandam,
    required this.auspiciousTime,
    this.inauspiciousTime,
    required this.vikramSamvat,
    required this.shakaSamvat,
  });

  factory PanchangDTO.fromJson(Map<String, dynamic> json) {
    // Helper to read either camelCase or snake_case key variants and also
    // accept backend variants like *_english / *_hindi. Returns the first
    // non-null value converted to String.
    String? _str(List<String> keys) {
      for (final k in keys) {
        if (json.containsKey(k) && json[k] != null) return json[k].toString();
      }
      return null;
    }

    int? _int(List<String> keys) {
      for (final k in keys) {
        if (json.containsKey(k) && json[k] != null) {
          final v = json[k];
          if (v is int) return v;
          if (v is String) return int.tryParse(v);
        }
      }
      return null;
    }

    final tithi = _str(['tithi', 'tithi_english', 'tithiEnglish']) ?? '';
    final sunrise = _str(['sunrise', 'sunrise_time']) ?? '';
    final sunset = _str(['sunset', 'sunset_time']) ?? '';
    
    // Debug: log the parsed values
    if (tithi.isNotEmpty) {
      print('[PanchangDTO] Parsed data - tithi: $tithi, sunrise: $sunrise, sunset: $sunset');
    }

    return PanchangDTO(
      tithiIndex: _int(['tithiIndex', 'tithi_index']) ?? 0,
      // tithi may be provided as 'tithi' or 'tithi_english' / 'tithiEnglish'
      tithi: tithi,
      tithiHindi: _str(['tithiHindi', 'tithi_hindi']) ?? '',
      nakshatraIndex: _int(['nakshatraIndex', 'nakshatra_index']) ?? 0,
      nakshatra: _str(['nakshatra', 'nakshatra_english', 'nakshatraEnglish']) ?? '',
      nakshatraHindi: _str(['nakshatraHindi', 'nakshatra_hindi']) ?? '',
      yogaIndex: _int(['yogaIndex', 'yoga_index']) ?? 0,
      yoga: _str(['yoga', 'yoga_english', 'yogaEnglish']) ?? '',
      yogaHindi: _str(['yogaHindi', 'yoga_hindi']) ?? '',
      karanaIndex: _int(['karanaIndex', 'karana_index']) ?? 0,
      karana: _str(['karana', 'karana_english', 'karanaEnglish']) ?? '',
      karanaHindi: _str(['karanaHindi', 'karana_hindi']) ?? '',
      paksha: _str(['paksha', 'paksha_english', 'pakshaEnglish']) ?? '',
      pakshaHindi: _str(['pakshaHindi', 'paksha_hindi']) ?? '',
      varaIndex: _int(['varaIndex', 'vara_index']) ?? 0,
      vara: _str(['vara', 'vara_english', 'varaEnglish']) ?? '',
      varaHindi: _str(['varaHindi', 'vara_hindi']) ?? '',
      hinduMonthIndex: _int(['hinduMonthIndex', 'hindu_month_index']) ?? 0,
      // month may be provided as 'hinduMonth' or 'hindu_month_english'
      hinduMonth: _str(['hinduMonth', 'hindu_month_english', 'hinduMonthEnglish']) ?? '',
      hinduMonthHindi: _str(['hinduMonthHindi', 'hindu_month_hindi']) ?? '',
      sunrise: sunrise,
      sunset: sunset,
      moonrise: _str(['moonrise', 'moonrise_time']),
      moonset: _str(['moonset', 'moonset_time']),
      rahuKaal: _str(['rahuKaal', 'rahu_kaal', 'rahuKaalam']) ?? '',
      gulikaKaal: _str(['gulikaKaal', 'gulika_kaal']) ?? '',
      yamagandam: _str(['yamagandam', 'yamagandam_time']) ?? '',
      auspiciousTime: _str(['auspiciousTime', 'auspicious_time']) ?? '',
      inauspiciousTime: _str(['inauspiciousTime', 'inauspicious_time']),
      vikramSamvat: _int(['vikramSamvat', 'vikram_samvat']) ?? 0,
      shakaSamvat: _int(['shakaSamvat', 'shaka_samvat']) ?? 0,
    );
  }

  /// Convert to domain entity
  PanchangEntity toEntity(DateTime date) {
    return PanchangEntity(
      date: date,
      tithi: tithi,
      tithiHindi: tithiHindi,
      nakshatra: nakshatra,
      nakshatraHindi: nakshatraHindi,
      yoga: yoga,
      yogaHindi: yogaHindi,
      karana: karana,
      karanaHindi: karanaHindi,
      vara: vara,
      varaHindi: varaHindi,
      paksha: paksha,
      pakshaHindi: pakshaHindi,
      month: hinduMonth,
      monthHindi: hinduMonthHindi,
      sunriseTime: sunrise,
      sunsetTime: sunset,
      auspiciousTime: auspiciousTime,
      inauspiciousTime: inauspiciousTime ?? '',
      rahuKaalam: rahuKaal,
      gulikaKaalam: gulikaKaal,
      yamagandam: yamagandam,
    );
  }
}

/// Scores DTO from API
class ScoresDTO {
  final int health;
  final int love;
  final int career;
  final int finance;
  final int family;
  final int overall;

  const ScoresDTO({
    required this.health,
    required this.love,
    required this.career,
    required this.finance,
    required this.family,
    required this.overall,
  });

  factory ScoresDTO.fromJson(Map<String, dynamic> json) {
    return ScoresDTO(
      health: json['health'] as int? ?? 50,
      love: json['love'] as int? ?? 50,
      career: json['career'] as int? ?? 50,
      finance: json['finance'] as int? ?? 50,
      family: json['family'] as int? ?? 50,
      overall: json['overall'] as int? ?? 50,
    );
  }

  /// Convert to domain entity
  ScoreEntity toEntity() {
    return ScoreEntity(
      health: health,
      love: love,
      career: career,
      finance: finance,
      family: family,
      overall: overall,
    );
  }
}

/// Rashifal DTO from API
class RashifalDTO {
  final String rashiId;
  final String titleHindi;
  final String titleEnglish;
  final String predictionHindi;
  final String predictionEnglish;
  final int luckyNumber;
  final String luckyColor;
  final String luckyColorHindi;
  final String compatibleRashi;
  final ScoresDTO scores;
  final List<String> tipsHindi;
  final List<String> tipsEnglish;
  final String remedyHindi;
  final String remedyEnglish;

  const RashifalDTO({
    required this.rashiId,
    required this.titleHindi,
    required this.titleEnglish,
    required this.predictionHindi,
    required this.predictionEnglish,
    required this.luckyNumber,
    required this.luckyColor,
    required this.luckyColorHindi,
    required this.compatibleRashi,
    required this.scores,
    required this.tipsHindi,
    required this.tipsEnglish,
    required this.remedyHindi,
    required this.remedyEnglish,
  });

  factory RashifalDTO.fromJson(Map<String, dynamic> json) {
    return RashifalDTO(
      rashiId: json['rashiId'] as String? ?? '',
      titleHindi: json['titleHindi'] as String? ?? '',
      titleEnglish: json['titleEnglish'] as String? ?? '',
      predictionHindi: json['predictionHindi'] as String? ?? '',
      predictionEnglish: json['predictionEnglish'] as String? ?? '',
      luckyNumber: json['luckyNumber'] as int? ?? 1,
      luckyColor: json['luckyColor'] as String? ?? '',
      luckyColorHindi: json['luckyColorHindi'] as String? ?? '',
      compatibleRashi: json['compatibleRashi'] as String? ?? '',
      scores: ScoresDTO.fromJson(json['scores'] as Map<String, dynamic>? ?? {}),
      tipsHindi: (json['tipsHindi'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      tipsEnglish: (json['tipsEnglish'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      remedyHindi: json['remedyHindi'] as String? ?? '',
      remedyEnglish: json['remedyEnglish'] as String? ?? '',
    );
  }

  /// Convert to domain entity
  RashifalEntity toEntity(DateTime date) {
    return RashifalEntity(
      rashiId: rashiId,
      date: date,
      titleHindi: titleHindi,
      titleEnglish: titleEnglish,
      predictionHindi: predictionHindi,
      predictionEnglish: predictionEnglish,
      luckyNumber: luckyNumber,
      luckyColor: luckyColor,
      luckyColorHindi: luckyColorHindi,
      compatibleRashi: compatibleRashi,
      scores: scores.toEntity(),
      tipsHindi: tipsHindi,
      tipsEnglish: tipsEnglish,
      remedyHindi: remedyHindi,
      remedyEnglish: remedyEnglish,
    );
  }
}

/// Daily Bundle DTO from API
class DailyBundleDTO {
  final String date;
  final PanchangDTO panchang;
  final Map<String, RashifalDTO> rashifal;

  const DailyBundleDTO({
    required this.date,
    required this.panchang,
    required this.rashifal,
  });

  factory DailyBundleDTO.fromJson(Map<String, dynamic> json) {
    final rashifalMap = <String, RashifalDTO>{};
    final rashifalJson = json['rashifal'] as Map<String, dynamic>? ?? {};
    
    rashifalJson.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        rashifalMap[key] = RashifalDTO.fromJson(value);
      }
    });

    return DailyBundleDTO(
      date: json['date'] as String? ?? '',
      panchang: PanchangDTO.fromJson(json['panchang'] as Map<String, dynamic>? ?? {}),
      rashifal: rashifalMap,
    );
  }

  /// Get the date as DateTime
  DateTime get dateTime => DateTime.parse(date);

  /// Convert rashifal map to entity map
  Map<String, RashifalEntity> toRashifalEntities() {
    final dt = dateTime;
    return rashifal.map((key, value) => MapEntry(key, value.toEntity(dt)));
  }

  /// Convert panchang to entity
  PanchangEntity toPanchangEntity() {
    return panchang.toEntity(dateTime);
  }
}

/// Festival DTO from API
class FestivalDTO {
  final String id;
  final String date;
  final String nameHindi;
  final String nameEnglish;
  final String descriptionHindi;
  final String descriptionEnglish;
  final String type;
  final String emoji;
  final bool isGazettedHoliday;
  final bool isMajor;
  final String region;

  const FestivalDTO({
    required this.id,
    required this.date,
    required this.nameHindi,
    required this.nameEnglish,
    required this.descriptionHindi,
    required this.descriptionEnglish,
    required this.type,
    required this.emoji,
    required this.isGazettedHoliday,
    required this.isMajor,
    required this.region,
  });

  factory FestivalDTO.fromJson(Map<String, dynamic> json) {
    return FestivalDTO(
      id: json['id'] as String? ?? '',
      date: json['date'] as String? ?? '',
      nameHindi: json['nameHindi'] as String? ?? '',
      nameEnglish: json['nameEnglish'] as String? ?? '',
      descriptionHindi: json['descriptionHindi'] as String? ?? '',
      descriptionEnglish: json['descriptionEnglish'] as String? ?? '',
      type: json['type'] as String? ?? 'Festival',
      emoji: json['emoji'] as String? ?? '🪔',
      isGazettedHoliday: json['isGazettedHoliday'] as bool? ?? false,
      isMajor: json['isMajor'] as bool? ?? true,
      region: json['region'] as String? ?? 'All India',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'nameHindi': nameHindi,
        'nameEnglish': nameEnglish,
        'descriptionHindi': descriptionHindi,
        'descriptionEnglish': descriptionEnglish,
        'type': type,
        'emoji': emoji,
        'isGazettedHoliday': isGazettedHoliday,
        'isMajor': isMajor,
        'region': region,
      };

  /// Convert to domain entity
  HinduHolidayEntity toEntity() {
    return HinduHolidayEntity(
      id: id,
      nameHindi: nameHindi,
      nameEnglish: nameEnglish,
      date: DateTime.parse(date),
      descriptionHindi: descriptionHindi,
      descriptionEnglish: descriptionEnglish,
      type: type,
      emoji: emoji,
    );
  }
}

/// Festival List DTO from API
class FestivalListDTO {
  final int year;
  final int totalCount;
  final List<FestivalDTO> festivals;

  const FestivalListDTO({
    required this.year,
    required this.totalCount,
    required this.festivals,
  });

  factory FestivalListDTO.fromJson(Map<String, dynamic> json) {
    return FestivalListDTO(
      year: json['year'] as int? ?? 0,
      totalCount: json['totalCount'] as int? ?? 0,
      festivals: (json['festivals'] as List<dynamic>?)
              ?.map((e) => FestivalDTO.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'year': year,
        'totalCount': totalCount,
        'festivals': festivals.map((f) => f.toJson()).toList(),
      };

  /// Convert to list of domain entities
  List<HinduHolidayEntity> toEntities() {
    return festivals.map((f) => f.toEntity()).toList();
  }
}

/// Data Check DTO from API
class DataCheckDTO {
  final String date;
  final bool changed;
  final String? reason;

  const DataCheckDTO({
    required this.date,
    required this.changed,
    this.reason,
  });

  factory DataCheckDTO.fromJson(Map<String, dynamic> json) {
    return DataCheckDTO(
      date: json['date'] as String? ?? '',
      changed: json['changed'] as bool? ?? false,
      reason: json['reason'] as String?,
    );
  }
}

/// Festival Check DTO from API
class FestivalCheckDTO {
  final int year;
  final bool changed;
  final String? reason;

  const FestivalCheckDTO({
    required this.year,
    required this.changed,
    this.reason,
  });

  factory FestivalCheckDTO.fromJson(Map<String, dynamic> json) {
    return FestivalCheckDTO(
      year: json['year'] as int? ?? 0,
      changed: json['changed'] as bool? ?? false,
      reason: json['reason'] as String?,
    );
  }
}

/// Calendar Day DTO from API
class CalendarDayDTO {
  final String date;
  final PanchangDTO panchang;
  final List<FestivalDTO> festivals;

  const CalendarDayDTO({
    required this.date,
    required this.panchang,
    required this.festivals,
  });

  factory CalendarDayDTO.fromJson(Map<String, dynamic> json) {
    return CalendarDayDTO(
      date: json['date'] as String? ?? '',
      panchang: PanchangDTO.fromJson(json['panchang'] as Map<String, dynamic>? ?? {}),
      festivals: (json['festivals'] as List<dynamic>?)
              ?.map((e) => FestivalDTO.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Get the date as DateTime
  DateTime get dateTime => DateTime.parse(date);

  /// Convert panchang to entity
  PanchangEntity toPanchangEntity() {
    return panchang.toEntity(dateTime);
  }

  /// Convert festivals to entities
  List<HinduHolidayEntity> toFestivalEntities() {
    return festivals.map((f) => f.toEntity()).toList();
  }
}

