import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';

class RashiEntity extends Equatable {
  final String id;
  final String nameHindi;
  final String nameEnglish;
  final String symbol;
  final String emoji;
  final String lord; // Ruling planet
  final String element; // Fire, Earth, Water, Air
  final String quality; // Cardinal, Fixed, Mutable
  final int number; // 1-12

  const RashiEntity({
    required this.id,
    required this.nameHindi,
    required this.nameEnglish,
    required this.symbol,
    required this.emoji,
    required this.lord,
    required this.element,
    required this.quality,
    required this.number,
  });

  @override
  List<Object?> get props => [id];
}

class RashifalEntity extends Equatable {
  final String rashiId;
  final DateTime date;
  final String titleHindi;
  final String titleEnglish;
  final String predictionHindi;
  final String predictionEnglish;
  final int luckyNumber;
  final String luckyColor;
  final String luckyColorHindi;
  final String compatibleRashi;
  final ScoreEntity scores;
  final List<String> tipsHindi;
  final List<String> tipsEnglish;
  final String remedyHindi;
  final String remedyEnglish;

  const RashifalEntity({
    required this.rashiId,
    required this.date,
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

  @override
  List<Object?> get props => [rashiId, date];
}

class ScoreEntity extends Equatable {
  final int health;
  final int love;
  final int career;
  final int finance;
  final int family;
  final int overall;

  const ScoreEntity({
    required this.health,
    required this.love,
    required this.career,
    required this.finance,
    required this.family,
    required this.overall,
  });

  @override
  List<Object?> get props => [health, love, career, finance, family, overall];
}

class UserProfileEntity extends Equatable {
  final String? name;
  final DateTime? dateOfBirth;
  final TimeOfDay? timeOfBirth;
  final String? placeOfBirth;
  final String? rashiId; // Calculated or manually set
  final bool isRashiKnown;
  final String languageCode;

  const UserProfileEntity({
    this.name,
    this.dateOfBirth,
    this.timeOfBirth,
    this.placeOfBirth,
    this.rashiId,
    required this.isRashiKnown,
    this.languageCode = 'hi',
  });

  UserProfileEntity copyWith({
    String? name,
    DateTime? dateOfBirth,
    TimeOfDay? timeOfBirth,
    String? placeOfBirth,
    String? rashiId,
    bool? isRashiKnown,
    String? languageCode,
  }) {
    return UserProfileEntity(
      name: name ?? this.name,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      timeOfBirth: timeOfBirth ?? this.timeOfBirth,
      placeOfBirth: placeOfBirth ?? this.placeOfBirth,
      rashiId: rashiId ?? this.rashiId,
      isRashiKnown: isRashiKnown ?? this.isRashiKnown,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  @override
  List<Object?> get props => [rashiId, dateOfBirth, languageCode];
}

// Panchang entity
class PanchangEntity extends Equatable {
  final DateTime date;
  final String tithi;
  final String tithiHindi;
  final String nakshatra;
  final String nakshatraHindi;
  final String yoga;
  final String yogaHindi;
  final String karana;
  final String karanaHindi;
  final String vara; // Day of week in Sanskrit
  final String varaHindi;
  final String paksha; // Shukla or Krishna
  final String pakshaHindi;
  final String month; // Hindu month
  final String monthHindi;
  final String sunriseTime;
  final String sunsetTime;
  final String auspiciousTime;
  final String inauspiciousTime;
  final String rahuKaalam;
  final String gulikaKaalam;
  final String yamagandam;

  const PanchangEntity({
    required this.date,
    required this.tithi,
    required this.tithiHindi,
    required this.nakshatra,
    required this.nakshatraHindi,
    required this.yoga,
    required this.yogaHindi,
    required this.karana,
    required this.karanaHindi,
    required this.vara,
    required this.varaHindi,
    required this.paksha,
    required this.pakshaHindi,
    required this.month,
    required this.monthHindi,
    required this.sunriseTime,
    required this.sunsetTime,
    required this.auspiciousTime,
    required this.inauspiciousTime,
    required this.rahuKaalam,
    required this.gulikaKaalam,
    required this.yamagandam,
  });

  @override
  List<Object?> get props => [date];
}

// Hindu Holiday entity
class HinduHolidayEntity extends Equatable {
  final String id;
  final String nameHindi;
  final String nameEnglish;
  final DateTime date;
  final String descriptionHindi;
  final String descriptionEnglish;
  final String type; // Festival, Vrat, Ekadashi, etc.
  final String emoji;

  const HinduHolidayEntity({
    required this.id,
    required this.nameHindi,
    required this.nameEnglish,
    required this.date,
    required this.descriptionHindi,
    required this.descriptionEnglish,
    required this.type,
    required this.emoji,
  });

  @override
  List<Object?> get props => [id, date];
}
