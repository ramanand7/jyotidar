import '../../../core/entities/rashi_entity.dart';

/// Model holding all info for a single calendar day
class CalendarDayInfo {
  final DateTime date;
  final String tithi;
  final String tithiHindi;
  final String nakshatra;
  final String nakshatraHindi;
  final String paksha;
  final String pakshaHindi;
  final String yoga;
  final String yogaHindi;
  final String karana;
  final String karanaHindi;
  final String hinduMonth;
  final String hinduMonthHindi;
  final String vara;
  final String varaHindi;
  final String sunrise;
  final String sunset;
  final List<HinduHolidayEntity> festivals;

  const CalendarDayInfo({
    required this.date,
    required this.tithi,
    required this.tithiHindi,
    required this.nakshatra,
    required this.nakshatraHindi,
    required this.paksha,
    required this.pakshaHindi,
    required this.yoga,
    required this.yogaHindi,
    required this.karana,
    required this.karanaHindi,
    required this.hinduMonth,
    required this.hinduMonthHindi,
    required this.vara,
    required this.varaHindi,
    required this.sunrise,
    required this.sunset,
    required this.festivals,
  });

  bool get hasFestival => festivals.isNotEmpty;
  int get tithiNumber => _tithiIndex(tithi) + 1;

  CalendarDayInfo copyWith({
    DateTime? date,
    String? tithi,
    String? tithiHindi,
    String? nakshatra,
    String? nakshatraHindi,
    String? paksha,
    String? pakshaHindi,
    String? yoga,
    String? yogaHindi,
    String? karana,
    String? karanaHindi,
    String? hinduMonth,
    String? hinduMonthHindi,
    String? vara,
    String? varaHindi,
    String? sunrise,
    String? sunset,
    List<HinduHolidayEntity>? festivals,
  }) {
    return CalendarDayInfo(
      date: date ?? this.date,
      tithi: tithi ?? this.tithi,
      tithiHindi: tithiHindi ?? this.tithiHindi,
      nakshatra: nakshatra ?? this.nakshatra,
      nakshatraHindi: nakshatraHindi ?? this.nakshatraHindi,
      paksha: paksha ?? this.paksha,
      pakshaHindi: pakshaHindi ?? this.pakshaHindi,
      yoga: yoga ?? this.yoga,
      yogaHindi: yogaHindi ?? this.yogaHindi,
      karana: karana ?? this.karana,
      karanaHindi: karanaHindi ?? this.karanaHindi,
      hinduMonth: hinduMonth ?? this.hinduMonth,
      hinduMonthHindi: hinduMonthHindi ?? this.hinduMonthHindi,
      vara: vara ?? this.vara,
      varaHindi: varaHindi ?? this.varaHindi,
      sunrise: sunrise ?? this.sunrise,
      sunset: sunset ?? this.sunset,
      festivals: festivals ?? this.festivals,
    );
  }
}

int _tithiIndex(String tithi) {
  const tithis = [
    'Pratipada', 'Dwitiya', 'Tritiya', 'Chaturthi', 'Panchami',
    'Shashthi', 'Saptami', 'Ashtami', 'Navami', 'Dashami',
    'Ekadashi', 'Dwadashi', 'Trayodashi', 'Chaturdashi', 'Purnima',
    'Pratipada', 'Dwitiya', 'Tritiya', 'Chaturthi', 'Panchami',
    'Shashthi', 'Saptami', 'Ashtami', 'Navami', 'Dashami',
    'Ekadashi', 'Dwadashi', 'Trayodashi', 'Chaturdashi', 'Amavasya',
  ];
  final idx = tithis.indexOf(tithi);
  return idx >= 0 ? idx : 0;
}

/// Hindu Calendar data source using algorithmic lunar calculations
class HinduCalendarDataSource {
  // Reference new moon: Jan 6, 2000 18:14 UTC (Julian Day 2451550.26)
  static const double _refNewMoonJD = 2451550.26;
  static const double _synodicMonth = 29.530588853; // days
  static const double _siderealMonth = 27.321661; // days for nakshatras

  // Tithis
  static const List<String> tithiNames = [
    'Pratipada', 'Dwitiya', 'Tritiya', 'Chaturthi', 'Panchami',
    'Shashthi', 'Saptami', 'Ashtami', 'Navami', 'Dashami',
    'Ekadashi', 'Dwadashi', 'Trayodashi', 'Chaturdashi', 'Purnima',
  ];
  static const List<String> tithiNamesHindi = [
    'प्रतिपदा', 'द्वितीया', 'तृतीया', 'चतुर्थी', 'पंचमी',
    'षष्ठी', 'सप्तमी', 'अष्टमी', 'नवमी', 'दशमी',
    'एकादशी', 'द्वादशी', 'त्रयोदशी', 'चतुर्दशी', 'पूर्णिमा',
  ];

  // Nakshatras
  static const List<String> nakshatraNames = [
    'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira',
    'Ardra', 'Punarvasu', 'Pushya', 'Ashlesha', 'Magha',
    'Purva Phalguni', 'Uttara Phalguni', 'Hasta', 'Chitra', 'Swati',
    'Vishakha', 'Anuradha', 'Jyeshtha', 'Mula', 'Purva Ashadha',
    'Uttara Ashadha', 'Shravana', 'Dhanishta', 'Shatabhisha',
    'Purva Bhadrapada', 'Uttara Bhadrapada', 'Revati',
  ];
  static const List<String> nakshatraNamesHindi = [
    'अश्विनी', 'भरणी', 'कृत्तिका', 'रोहिणी', 'मृगशिरा',
    'आर्द्रा', 'पुनर्वसु', 'पुष्य', 'अश्लेषा', 'मघा',
    'पूर्वा फाल्गुनी', 'उत्तरा फाल्गुनी', 'हस्त', 'चित्रा', 'स्वाती',
    'विशाखा', 'अनुराधा', 'ज्येष्ठा', 'मूल', 'पूर्वाषाढ़ा',
    'उत्तराषाढ़ा', 'श्रवण', 'धनिष्ठा', 'शतभिषा',
    'पूर्वा भाद्रपद', 'उत्तरा भाद्रपद', 'रेवती',
  ];

  // Yogas
  static const List<String> yogaNames = [
    'Vishkambha', 'Preeti', 'Ayushman', 'Saubhagya', 'Shobhana',
    'Atiganda', 'Sukarma', 'Dhriti', 'Shoola', 'Ganda',
    'Vriddhi', 'Dhruva', 'Vyaghata', 'Harshana', 'Vajra',
    'Siddhi', 'Vyatipata', 'Variyan', 'Parigha', 'Shiva',
    'Siddha', 'Sadhya', 'Shubha', 'Shukla', 'Brahma',
    'Indra', 'Vaidhriti',
  ];
  static const List<String> yogaNamesHindi = [
    'विष्कम्भ', 'प्रीति', 'आयुष्मान', 'सौभाग्य', 'शोभन',
    'अतिगण्ड', 'सुकर्मा', 'धृति', 'शूल', 'गण्ड',
    'वृद्धि', 'ध्रुव', 'व्याघात', 'हर्षण', 'वज्र',
    'सिद्धि', 'व्यतीपात', 'वरीयान', 'परिघ', 'शिव',
    'सिद्ध', 'साध्य', 'शुभ', 'शुक्ल', 'ब्रह्म',
    'इन्द्र', 'वैधृति',
  ];

  // Karanas
  static const List<String> karanaNames = [
    'Bava', 'Balava', 'Kaulava', 'Taitila', 'Gara',
    'Vanija', 'Vishti', 'Shakuni', 'Chatushpada', 'Naga', 'Kimstughna',
  ];
  static const List<String> karanaNamesHindi = [
    'बव', 'बालव', 'कौलव', 'तैतिल', 'गर',
    'वणिज', 'विष्टि', 'शकुनि', 'चतुष्पद', 'नाग', 'किंस्तुघ्न',
  ];

  // Hindu months
  static const List<String> hinduMonths = [
    'Chaitra', 'Vaishakha', 'Jyeshtha', 'Ashadha',
    'Shravana', 'Bhadrapada', 'Ashwin', 'Kartik',
    'Margashirsha', 'Pausha', 'Magha', 'Phalguna',
  ];
  static const List<String> hinduMonthsHindi = [
    'चैत्र', 'वैशाख', 'ज्येष्ठ', 'आषाढ़',
    'श्रावण', 'भाद्रपद', 'आश्विन', 'कार्तिक',
    'मार्गशीर्ष', 'पौष', 'माघ', 'फाल्गुन',
  ];

  // Day names
  static const List<String> varaNames = [
    'Ravivara', 'Somvara', 'Mangalvara', 'Budhvara',
    'Guruvara', 'Shukravara', 'Shanivara',
  ];
  static const List<String> varaNamesHindi = [
    'रविवार', 'सोमवार', 'मंगलवार', 'बुधवार',
    'गुरुवार', 'शुक्रवार', 'शनिवार',
  ];

  static const List<String> varaNamesShortHindi = [
    'रवि', 'सोम', 'मंगल', 'बुध', 'गुरु', 'शुक्र', 'शनि',
  ];
  static const List<String> varaNamesShortEn = [
    'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
  ];

  /// Convert DateTime to Julian Day Number
  static double _toJulianDay(DateTime dt) {
    final y = dt.year;
    final m = dt.month;
    final d = dt.day + (dt.hour + dt.minute / 60.0) / 24.0;
    final a = ((14 - m) / 12).floor();
    final y1 = y + 4800 - a;
    final m1 = m + 12 * a - 3;
    return d + ((153 * m1 + 2) / 5).floor() + 365 * y1 +
        (y1 / 4).floor() - (y1 / 100).floor() + (y1 / 400).floor() - 32045;
  }

  /// Get tithi index (0-29) for a given date
  static int _getTithiIndex(DateTime date) {
    final jd = _toJulianDay(date);
    final daysSinceRef = jd - _refNewMoonJD;
    final lunarDay = (daysSinceRef % _synodicMonth);
    final tithiIdx = ((lunarDay / _synodicMonth) * 30).floor();
    return tithiIdx.clamp(0, 29);
  }

  /// Get nakshatra index (0-26) for a given date
  static int _getNakshatraIndex(DateTime date) {
    final jd = _toJulianDay(date);
    // Reference: known nakshatra position
    const refNakshatraJD = 2451545.0; // J2000.0
    final daysSinceRef = jd - refNakshatraJD;
    final nakshatraPos = (daysSinceRef % _siderealMonth) / _siderealMonth * 27;
    return nakshatraPos.floor().clamp(0, 26);
  }

  /// Get yoga index (0-26)
  static int _getYogaIndex(DateTime date) {
    final jd = _toJulianDay(date);
    // Yoga = (Sun longitude + Moon longitude) / (360/27)
    // Approximation based on lunar day
    final daysSinceRef = jd - _refNewMoonJD;
    final yogaIdx = ((daysSinceRef * 1.0146) % 27).floor();
    return yogaIdx.clamp(0, 26);
  }

  /// Get karana index
  static int _getKaranaIndex(DateTime date) {
    final tithiIdx = _getTithiIndex(date);
    // Each tithi has 2 karanas, cycle through 7 movable karanas
    final karanaNum = (tithiIdx * 2) % 7;
    return karanaNum.clamp(0, 6);
  }

  /// Get Hindu month approximation from Gregorian date
  static int _getHinduMonthIndex(DateTime date) {
    // Approximate: Chaitra starts mid-March
    // Map: Mar-Apr=Chaitra, Apr-May=Vaishakha, etc.
    final m = date.month;
    final d = date.day;
    if ((m == 3 && d >= 22) || (m == 4 && d <= 20)) return 0; // Chaitra
    if ((m == 4 && d >= 21) || (m == 5 && d <= 20)) return 1; // Vaishakha
    if ((m == 5 && d >= 21) || (m == 6 && d <= 20)) return 2; // Jyeshtha
    if ((m == 6 && d >= 21) || (m == 7 && d <= 21)) return 3; // Ashadha
    if ((m == 7 && d >= 22) || (m == 8 && d <= 21)) return 4; // Shravana
    if ((m == 8 && d >= 22) || (m == 9 && d <= 21)) return 5; // Bhadrapada
    if ((m == 9 && d >= 22) || (m == 10 && d <= 21)) return 6; // Ashwin
    if ((m == 10 && d >= 22) || (m == 11 && d <= 20)) return 7; // Kartik
    if ((m == 11 && d >= 21) || (m == 12 && d <= 20)) return 8; // Margashirsha
    if ((m == 12 && d >= 21) || (m == 1 && d <= 19)) return 9; // Pausha
    if ((m == 1 && d >= 20) || (m == 2 && d <= 17)) return 10; // Magha
    return 11; // Phalguna
  }

  /// Compute sunrise/sunset (approximate for India ~28.6°N)
  static String _getSunrise(DateTime date) {
    // Approximate: earliest ~5:25 in June, latest ~7:10 in Dec
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    final variation = 52 * (1 - ((dayOfYear - 172).abs() / 182.0)); // minutes from 7:10
    final totalMinutes = (7 * 60 + 10 - variation).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} AM';
  }

  static String _getSunset(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    final variation = 65 * (1 - ((dayOfYear - 172).abs() / 182.0));
    final totalMinutes = (5 * 60 + 30 + variation).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    final displayH = h > 12 ? h - 12 : h;
    return '${displayH.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} PM';
  }

  /// Get complete day info for a date
  static CalendarDayInfo getDayInfo(DateTime date) {
    final tithiRaw = _getTithiIndex(date);
    final isKrishnaPaksha = tithiRaw >= 15;
    final tithiInPaksha = tithiRaw % 15;

    String tithiEn, tithiHi;
    if (tithiRaw == 14) {
      tithiEn = 'Purnima';
      tithiHi = 'पूर्णिमा';
    } else if (tithiRaw == 29) {
      tithiEn = 'Amavasya';
      tithiHi = 'अमावस्या';
    } else {
      tithiEn = tithiNames[tithiInPaksha];
      tithiHi = tithiNamesHindi[tithiInPaksha];
    }

    final nakshatraIdx = _getNakshatraIndex(date);
    final yogaIdx = _getYogaIndex(date);
    final karanaIdx = _getKaranaIndex(date);
    final hinduMonthIdx = _getHinduMonthIndex(date);
    final weekday = date.weekday % 7; // 0=Sun, 1=Mon...6=Sat

    final festivals = _getFestivalsForDate(date);

    return _buildDayInfo(date, tithiEn, tithiHi, nakshatraIdx, yogaIdx,
        karanaIdx, hinduMonthIdx, weekday, isKrishnaPaksha, festivals);
  }

  /// Same as getDayInfo but uses a pre-built festival map (from API).
  static CalendarDayInfo getDayInfoWithFestivalMap(
      DateTime date, Map<String, List<HinduHolidayEntity>> festivalMap) {
    final tithiRaw = _getTithiIndex(date);
    final isKrishnaPaksha = tithiRaw >= 15;
    final tithiInPaksha = tithiRaw % 15;

    String tithiEn, tithiHi;
    if (tithiRaw == 14) {
      tithiEn = 'Purnima';
      tithiHi = 'पूर्णिमा';
    } else if (tithiRaw == 29) {
      tithiEn = 'Amavasya';
      tithiHi = 'अमावस्या';
    } else {
      tithiEn = tithiNames[tithiInPaksha];
      tithiHi = tithiNamesHindi[tithiInPaksha];
    }

    final nakshatraIdx = _getNakshatraIndex(date);
    final yogaIdx = _getYogaIndex(date);
    final karanaIdx = _getKaranaIndex(date);
    final hinduMonthIdx = _getHinduMonthIndex(date);
    final weekday = date.weekday % 7;

    final key =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final festivals = festivalMap[key] ?? [];

    return _buildDayInfo(date, tithiEn, tithiHi, nakshatraIdx, yogaIdx,
        karanaIdx, hinduMonthIdx, weekday, isKrishnaPaksha, festivals);
  }

  static CalendarDayInfo _buildDayInfo(
      DateTime date,
      String tithiEn,
      String tithiHi,
      int nakshatraIdx,
      int yogaIdx,
      int karanaIdx,
      int hinduMonthIdx,
      int weekday,
      bool isKrishnaPaksha,
      List<HinduHolidayEntity> festivals) {
    return CalendarDayInfo(
      date: date,
      tithi: tithiEn,
      tithiHindi: tithiHi,
      nakshatra: nakshatraNames[nakshatraIdx],
      nakshatraHindi: nakshatraNamesHindi[nakshatraIdx],
      paksha: isKrishnaPaksha ? 'Krishna Paksha' : 'Shukla Paksha',
      pakshaHindi: isKrishnaPaksha ? 'कृष्ण पक्ष' : 'शुक्ल पक्ष',
      yoga: yogaNames[yogaIdx],
      yogaHindi: yogaNamesHindi[yogaIdx],
      karana: karanaNames[karanaIdx],
      karanaHindi: karanaNamesHindi[karanaIdx],
      hinduMonth: hinduMonths[hinduMonthIdx],
      hinduMonthHindi: hinduMonthsHindi[hinduMonthIdx],
      vara: varaNames[weekday],
      varaHindi: varaNamesHindi[weekday],
      sunrise: _getSunrise(date),
      sunset: _getSunset(date),
      festivals: festivals,
    );
  }

  /// Get all day info for a month.
  /// Pass [festivalMap] (built from API data) to override the hardcoded list.
  static Map<DateTime, CalendarDayInfo> getMonthData(int year, int month,
      {Map<String, List<HinduHolidayEntity>>? festivalMap}) {
    final map = <DateTime, CalendarDayInfo>{};
    final daysInMonth = DateTime(year, month + 1, 0).day;
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(year, month, d);
      map[date] = festivalMap != null
          ? getDayInfoWithFestivalMap(date, festivalMap)
          : getDayInfo(date);
    }
    return map;
  }

  /// Build a festival lookup map from a list (key = 'YYYY-MM-DD').
  static Map<String, List<HinduHolidayEntity>> buildFestivalMap(
      List<HinduHolidayEntity> festivals) {
    final map = <String, List<HinduHolidayEntity>>{};
    for (final f in festivals) {
      final key =
          '${f.date.year}-${f.date.month.toString().padLeft(2, '0')}-${f.date.day.toString().padLeft(2, '0')}';
      map.putIfAbsent(key, () => []);
      map[key]!.add(f);
    }
    return map;
  }

  /// Get festivals for a specific date
  static List<HinduHolidayEntity> _getFestivalsForDate(DateTime date) {
    final key = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return _allFestivals[key] ?? [];
  }

  /// Get all festivals for a month
  static List<HinduHolidayEntity> getFestivalsForMonth(int year, int month) {
    final festivals = <HinduHolidayEntity>[];
    final allForYear = getAllFestivalsForYear(year);
    for (final f in allForYear) {
      if (f.date.month == month) {
        festivals.add(f);
      }
    }
    festivals.sort((a, b) => a.date.compareTo(b.date));
    return festivals;
  }

  /// Get upcoming festivals from a date
  static List<HinduHolidayEntity> getUpcomingFestivals(DateTime from, int count) {
    final all = <HinduHolidayEntity>[];
    // Check current year and next year
    all.addAll(getAllFestivalsForYear(from.year));
    all.addAll(getAllFestivalsForYear(from.year + 1));
    all.sort((a, b) => a.date.compareTo(b.date));

    final upcoming = all.where((f) =>
        f.date.isAfter(from.subtract(const Duration(days: 1)))).take(count).toList();
    return upcoming;
  }

  /// Get all festivals for a year (comprehensive Hindu calendar)
  static List<HinduHolidayEntity> getAllFestivalsForYear(int year) {
    return _buildFestivalsForYear(year);
  }

  // Build the festival lookup map
  static final Map<String, List<HinduHolidayEntity>> _allFestivals = _buildAllFestivalsMap();

  static Map<String, List<HinduHolidayEntity>> _buildAllFestivalsMap() {
    final map = <String, List<HinduHolidayEntity>>{};
    // Build for current year range
    final now = DateTime.now();
    for (int y = now.year - 1; y <= now.year + 2; y++) {
      for (final f in _buildFestivalsForYear(y)) {
        final key = '${f.date.year}-${f.date.month.toString().padLeft(2, '0')}-${f.date.day.toString().padLeft(2, '0')}';
        map.putIfAbsent(key, () => []);
        map[key]!.add(f);
      }
    }
    return map;
  }

  static List<HinduHolidayEntity> _buildFestivalsForYear(int y) {
    return [
      // ── January ──
      HinduHolidayEntity(
        id: 'new_year_$y', nameHindi: 'नव वर्ष', nameEnglish: 'New Year',
        date: DateTime(y, 1, 1),
        descriptionHindi: 'अंग्रेजी नव वर्ष का शुभारंभ', descriptionEnglish: 'Start of the Gregorian New Year',
        type: 'Festival', emoji: '🎉',
      ),
      HinduHolidayEntity(
        id: 'lohri_$y', nameHindi: 'लोहड़ी', nameEnglish: 'Lohri',
        date: DateTime(y, 1, 13),
        descriptionHindi: 'शीत ऋतु के अंत का उत्सव। अग्नि के चारों ओर नाचना और रेवड़ी बांटना।',
        descriptionEnglish: 'Festival marking end of winter. Dancing around bonfire and sharing rewri.',
        type: 'Festival', emoji: '🔥',
      ),
      HinduHolidayEntity(
        id: 'makar_sankranti_$y', nameHindi: 'मकर संक्रांति', nameEnglish: 'Makar Sankranti',
        date: DateTime(y, 1, 14),
        descriptionHindi: 'सूर्य के मकर राशि में प्रवेश का उत्सव। तिल-गुड़ का दान शुभ है।',
        descriptionEnglish: 'Festival of Sun entering Capricorn. Donating sesame-jaggery is auspicious.',
        type: 'Festival', emoji: '🌞',
      ),
      HinduHolidayEntity(
        id: 'pongal_$y', nameHindi: 'पोंगल', nameEnglish: 'Pongal',
        date: DateTime(y, 1, 15),
        descriptionHindi: 'दक्षिण भारत का प्रमुख फसल उत्सव', descriptionEnglish: 'Major harvest festival of South India',
        type: 'Festival', emoji: '🌾',
      ),
      HinduHolidayEntity(
        id: 'republic_day_$y', nameHindi: 'गणतंत्र दिवस', nameEnglish: 'Republic Day',
        date: DateTime(y, 1, 26),
        descriptionHindi: 'भारतीय गणतंत्र दिवस। संविधान लागू होने का दिन।',
        descriptionEnglish: 'Indian Republic Day. The day constitution came into effect.',
        type: 'National', emoji: '🇮🇳',
      ),

      // ── February ──
      HinduHolidayEntity(
        id: 'vasant_panchami_$y', nameHindi: 'वसंत पंचमी', nameEnglish: 'Vasant Panchami',
        date: DateTime(y, 2, 2),
        descriptionHindi: 'माँ सरस्वती की पूजा का दिन। विद्या और कला की देवी की आराधना।',
        descriptionEnglish: 'Day of Saraswati Puja. Worship of goddess of knowledge and arts.',
        type: 'Festival', emoji: '🌸',
      ),
      HinduHolidayEntity(
        id: 'maha_shivaratri_$y', nameHindi: 'महा शिवरात्रि', nameEnglish: 'Maha Shivaratri',
        date: DateTime(y, 2, 26),
        descriptionHindi: 'भगवान शिव की महान रात्रि। व्रत रखना और शिवलिंग पर जल अर्पित करना शुभ।',
        descriptionEnglish: 'Great night of Lord Shiva. Fasting and offering water on Shivalinga is auspicious.',
        type: 'Festival', emoji: '🔱',
      ),

      // ── March ──
      HinduHolidayEntity(
        id: 'holika_dahan_$y', nameHindi: 'होलिका दहन', nameEnglish: 'Holika Dahan',
        date: DateTime(y, 3, 13),
        descriptionHindi: 'होली से एक दिन पहले। बुराई पर अच्छाई की जीत का प्रतीक।',
        descriptionEnglish: 'Day before Holi. Symbol of victory of good over evil.',
        type: 'Festival', emoji: '🔥',
      ),
      HinduHolidayEntity(
        id: 'holi_$y', nameHindi: 'होली', nameEnglish: 'Holi',
        date: DateTime(y, 3, 14),
        descriptionHindi: 'रंगों का त्योहार। प्रेम और भाईचारे का उत्सव।',
        descriptionEnglish: 'Festival of Colors. Celebration of love and brotherhood.',
        type: 'Festival', emoji: '🎨',
      ),
      HinduHolidayEntity(
        id: 'hindu_nav_varsh_$y', nameHindi: 'हिंदू नव वर्ष (चैत्र शुक्ल प्रतिपदा)', nameEnglish: 'Hindu New Year (Chaitra Shukla Pratipada)',
        date: DateTime(y, 3, 30),
        descriptionHindi: 'विक्रम संवत का नया वर्ष। नव संवत्सर का शुभारंभ।',
        descriptionEnglish: 'Vikram Samvat New Year. Beginning of new Samvatsar.',
        type: 'Festival', emoji: '🪷',
      ),
      HinduHolidayEntity(
        id: 'gudi_padwa_$y', nameHindi: 'गुड़ी पड़वा', nameEnglish: 'Gudi Padwa',
        date: DateTime(y, 3, 30),
        descriptionHindi: 'मराठी नव वर्ष। चैत्र शुक्ल प्रतिपदा को मनाया जाता है।',
        descriptionEnglish: 'Marathi New Year. Celebrated on Chaitra Shukla Pratipada.',
        type: 'Festival', emoji: '🏳️',
      ),
      HinduHolidayEntity(
        id: 'ugadi_$y', nameHindi: 'उगादी', nameEnglish: 'Ugadi',
        date: DateTime(y, 3, 30),
        descriptionHindi: 'तेलुगु और कन्नड़ नव वर्ष', descriptionEnglish: 'Telugu and Kannada New Year',
        type: 'Festival', emoji: '🌿',
      ),

      // ── April ──
      HinduHolidayEntity(
        id: 'chaitra_navratri_$y', nameHindi: 'चैत्र नवरात्रि', nameEnglish: 'Chaitra Navratri',
        date: DateTime(y, 3, 30),
        descriptionHindi: 'माँ दुर्गा की नौ दिनों की आराधना। शक्ति पूजा का पर्व।',
        descriptionEnglish: 'Nine days of worship of Goddess Durga. Festival of Shakti Puja.',
        type: 'Festival', emoji: '🪔',
      ),
      HinduHolidayEntity(
        id: 'ram_navami_$y', nameHindi: 'राम नवमी', nameEnglish: 'Ram Navami',
        date: DateTime(y, 4, 6),
        descriptionHindi: 'भगवान श्री राम का जन्मोत्सव। व्रत और रामायण पाठ शुभ।',
        descriptionEnglish: 'Birth anniversary of Lord Shri Ram. Fasting and Ramayana recitation is auspicious.',
        type: 'Festival', emoji: '🏹',
      ),
      HinduHolidayEntity(
        id: 'hanuman_jayanti_$y', nameHindi: 'हनुमान जयंती', nameEnglish: 'Hanuman Jayanti',
        date: DateTime(y, 4, 12),
        descriptionHindi: 'भगवान हनुमान का जन्मदिन। हनुमान चालीसा पाठ शुभ।',
        descriptionEnglish: 'Birthday of Lord Hanuman. Reciting Hanuman Chalisa is auspicious.',
        type: 'Festival', emoji: '🐒',
      ),
      HinduHolidayEntity(
        id: 'baisakhi_$y', nameHindi: 'बैसाखी', nameEnglish: 'Baisakhi',
        date: DateTime(y, 4, 14),
        descriptionHindi: 'पंजाबी नव वर्ष और फसल कटाई का उत्सव।',
        descriptionEnglish: 'Punjabi New Year and harvest festival.',
        type: 'Festival', emoji: '🌾',
      ),
      HinduHolidayEntity(
        id: 'akshaya_tritiya_$y', nameHindi: 'अक्षय तृतीया', nameEnglish: 'Akshaya Tritiya',
        date: DateTime(y, 4, 30),
        descriptionHindi: 'स्वयंसिद्ध मुहूर्त। सोना खरीदना और दान करना शुभ।',
        descriptionEnglish: 'Self-auspicious muhurta. Buying gold and donating is auspicious.',
        type: 'Festival', emoji: '🌟',
      ),

      // ── May ──
      HinduHolidayEntity(
        id: 'buddha_purnima_$y', nameHindi: 'बुद्ध पूर्णिमा', nameEnglish: 'Buddha Purnima',
        date: DateTime(y, 5, 12),
        descriptionHindi: 'भगवान बुद्ध का जन्मदिन। ध्यान और दान पुण्यकारी।',
        descriptionEnglish: 'Birthday of Lord Buddha. Meditation and charity is meritorious.',
        type: 'Festival', emoji: '☮️',
      ),
      HinduHolidayEntity(
        id: 'vat_savitri_$y', nameHindi: 'वट सावित्री व्रत', nameEnglish: 'Vat Savitri Vrat',
        date: DateTime(y, 5, 30),
        descriptionHindi: 'सुहागिन महिलाओं का व्रत। पति की दीर्घायु के लिए।',
        descriptionEnglish: 'Married women fast for husband\'s long life.',
        type: 'Vrat', emoji: '🌳',
      ),

      // ── June ──
      HinduHolidayEntity(
        id: 'nirjala_ekadashi_$y', nameHindi: 'निर्जला एकादशी', nameEnglish: 'Nirjala Ekadashi',
        date: DateTime(y, 6, 11),
        descriptionHindi: 'सबसे कठिन एकादशी व्रत। जल भी नहीं पीते।',
        descriptionEnglish: 'Most strict Ekadashi fast. No water is consumed.',
        type: 'Ekadashi', emoji: '🙏',
      ),
      HinduHolidayEntity(
        id: 'ganga_dussehra_$y', nameHindi: 'गंगा दशहरा', nameEnglish: 'Ganga Dussehra',
        date: DateTime(y, 6, 6),
        descriptionHindi: 'गंगा नदी के पृथ्वी पर अवतरण का दिन।',
        descriptionEnglish: 'Day of Ganga river\'s descent to earth.',
        type: 'Festival', emoji: '🌊',
      ),
      HinduHolidayEntity(
        id: 'jagannath_rath_yatra_$y', nameHindi: 'जगन्नाथ रथ यात्रा', nameEnglish: 'Jagannath Rath Yatra',
        date: DateTime(y, 6, 27),
        descriptionHindi: 'भगवान जगन्नाथ की रथ यात्रा। पुरी का प्रसिद्ध उत्सव।',
        descriptionEnglish: 'Chariot procession of Lord Jagannath. Famous festival of Puri.',
        type: 'Festival', emoji: '🛕',
      ),

      // ── July ──
      HinduHolidayEntity(
        id: 'devshayani_ekadashi_$y', nameHindi: 'देवशयनी एकादशी', nameEnglish: 'Devshayani Ekadashi',
        date: DateTime(y, 7, 6),
        descriptionHindi: 'भगवान विष्णु के शयन काल का आरंभ। चातुर्मास शुरू।',
        descriptionEnglish: 'Beginning of Lord Vishnu\'s sleeping period. Chaturmas begins.',
        type: 'Ekadashi', emoji: '🕉️',
      ),
      HinduHolidayEntity(
        id: 'guru_purnima_$y', nameHindi: 'गुरु पूर्णिमा', nameEnglish: 'Guru Purnima',
        date: DateTime(y, 7, 10),
        descriptionHindi: 'गुरुओं को समर्पित पर्व। गुरु का आशीर्वाद लें।',
        descriptionEnglish: 'Festival dedicated to teachers. Seek guru\'s blessings.',
        type: 'Festival', emoji: '🎓',
      ),

      // ── August ──
      HinduHolidayEntity(
        id: 'hariyali_teej_$y', nameHindi: 'हरियाली तीज', nameEnglish: 'Hariyali Teej',
        date: DateTime(y, 8, 5),
        descriptionHindi: 'श्रावण शुक्ल तृतीया। सुहागिन महिलाओं का त्योहार।',
        descriptionEnglish: 'Festival of married women. Celebrated in Shravan month.',
        type: 'Festival', emoji: '💚',
      ),
      HinduHolidayEntity(
        id: 'nag_panchami_$y', nameHindi: 'नाग पंचमी', nameEnglish: 'Nag Panchami',
        date: DateTime(y, 8, 8),
        descriptionHindi: 'नागों की पूजा का दिन। दूध अर्पित करना शुभ।',
        descriptionEnglish: 'Day of snake worship. Offering milk is auspicious.',
        type: 'Festival', emoji: '🐍',
      ),
      HinduHolidayEntity(
        id: 'independence_day_$y', nameHindi: 'स्वतंत्रता दिवस', nameEnglish: 'Independence Day',
        date: DateTime(y, 8, 15),
        descriptionHindi: 'भारत का स्वतंत्रता दिवस', descriptionEnglish: 'India\'s Independence Day',
        type: 'National', emoji: '🇮🇳',
      ),
      HinduHolidayEntity(
        id: 'raksha_bandhan_$y', nameHindi: 'रक्षा बंधन', nameEnglish: 'Raksha Bandhan',
        date: DateTime(y, 8, 19),
        descriptionHindi: 'भाई-बहन के प्रेम का पर्व। राखी बांधने का उत्सव।',
        descriptionEnglish: 'Festival of sibling love. Sisters tie rakhi on brothers\' wrist.',
        type: 'Festival', emoji: '🪢',
      ),
      HinduHolidayEntity(
        id: 'janmashtami_$y', nameHindi: 'जन्माष्टमी', nameEnglish: 'Janmashtami',
        date: DateTime(y, 8, 26),
        descriptionHindi: 'भगवान श्री कृष्ण का जन्मोत्सव। मध्यरात्रि पूजा।',
        descriptionEnglish: 'Birth anniversary of Lord Krishna. Midnight worship.',
        type: 'Festival', emoji: '🦚',
      ),

      // ── September ──
      HinduHolidayEntity(
        id: 'ganesh_chaturthi_$y', nameHindi: 'गणेश चतुर्थी', nameEnglish: 'Ganesh Chaturthi',
        date: DateTime(y, 9, 5),
        descriptionHindi: 'भगवान गणेश के जन्म का उत्सव। मोदक अर्पित करें।',
        descriptionEnglish: 'Birth festival of Lord Ganesha. Offer modak.',
        type: 'Festival', emoji: '🐘',
      ),
      HinduHolidayEntity(
        id: 'anant_chaturdashi_$y', nameHindi: 'अनंत चतुर्दशी', nameEnglish: 'Anant Chaturdashi',
        date: DateTime(y, 9, 15),
        descriptionHindi: 'गणेश विसर्जन का दिन। भगवान विष्णु की पूजा।',
        descriptionEnglish: 'Day of Ganesh Visarjan. Worship of Lord Vishnu.',
        type: 'Festival', emoji: '🌊',
      ),
      HinduHolidayEntity(
        id: 'onam_$y', nameHindi: 'ओणम', nameEnglish: 'Onam',
        date: DateTime(y, 9, 5),
        descriptionHindi: 'केरल का प्रमुख फसल उत्सव।', descriptionEnglish: 'Major harvest festival of Kerala.',
        type: 'Festival', emoji: '🏵️',
      ),

      // ── October ──
      HinduHolidayEntity(
        id: 'navratri_$y', nameHindi: 'शारदीय नवरात्रि', nameEnglish: 'Sharadiya Navratri',
        date: DateTime(y, 10, 2),
        descriptionHindi: 'माँ दुर्गा के नौ रूपों की 9 दिन आराधना। व्रत और पूजा शुभ।',
        descriptionEnglish: 'Nine days worship of nine forms of Goddess Durga.',
        type: 'Festival', emoji: '🪔',
      ),
      HinduHolidayEntity(
        id: 'gandhi_jayanti_$y', nameHindi: 'गांधी जयंती', nameEnglish: 'Gandhi Jayanti',
        date: DateTime(y, 10, 2),
        descriptionHindi: 'राष्ट्रपिता महात्मा गांधी का जन्मदिन', descriptionEnglish: 'Birthday of Father of the Nation Mahatma Gandhi',
        type: 'National', emoji: '🕊️',
      ),
      HinduHolidayEntity(
        id: 'durga_ashtami_$y', nameHindi: 'दुर्गा अष्टमी', nameEnglish: 'Durga Ashtami',
        date: DateTime(y, 10, 9),
        descriptionHindi: 'नवरात्रि की अष्टमी। कन्या पूजन और हवन शुभ।',
        descriptionEnglish: 'Ashtami of Navratri. Kanya Pujan and Havan is auspicious.',
        type: 'Festival', emoji: '🔥',
      ),
      HinduHolidayEntity(
        id: 'maha_navami_$y', nameHindi: 'महा नवमी', nameEnglish: 'Maha Navami',
        date: DateTime(y, 10, 10),
        descriptionHindi: 'नवरात्रि की नवमी। माँ सिद्धिदात्री की पूजा।',
        descriptionEnglish: 'Navami of Navratri. Worship of Goddess Siddhidatri.',
        type: 'Festival', emoji: '🌺',
      ),
      HinduHolidayEntity(
        id: 'dussehra_$y', nameHindi: 'दशहरा (विजयदशमी)', nameEnglish: 'Dussehra (Vijaya Dashami)',
        date: DateTime(y, 10, 11),
        descriptionHindi: 'बुराई पर अच्छाई की जीत। रावण दहन का उत्सव।',
        descriptionEnglish: 'Victory of good over evil. Festival of Ravana effigy burning.',
        type: 'Festival', emoji: '🔥',
      ),
      HinduHolidayEntity(
        id: 'karva_chauth_$y', nameHindi: 'करवा चौथ', nameEnglish: 'Karva Chauth',
        date: DateTime(y, 10, 20),
        descriptionHindi: 'पति की दीर्घायु के लिए सुहागिन महिलाओं का व्रत।',
        descriptionEnglish: 'Married women fast for husband\'s long life.',
        type: 'Vrat', emoji: '🌙',
      ),
      HinduHolidayEntity(
        id: 'dhanteras_$y', nameHindi: 'धनतेरस', nameEnglish: 'Dhanteras',
        date: DateTime(y, 10, 29),
        descriptionHindi: 'धन और समृद्धि का पर्व। सोना-चांदी खरीदना शुभ।',
        descriptionEnglish: 'Festival of wealth. Buying gold-silver is auspicious.',
        type: 'Festival', emoji: '💰',
      ),
      HinduHolidayEntity(
        id: 'narak_chaturdashi_$y', nameHindi: 'नरक चतुर्दशी (छोटी दिवाली)', nameEnglish: 'Narak Chaturdashi (Choti Diwali)',
        date: DateTime(y, 10, 30),
        descriptionHindi: 'दीपावली से एक दिन पहले। दीपों की रोशनी।',
        descriptionEnglish: 'Day before Diwali. Festival of lights.',
        type: 'Festival', emoji: '🪔',
      ),
      HinduHolidayEntity(
        id: 'diwali_$y', nameHindi: 'दीपावली', nameEnglish: 'Diwali',
        date: DateTime(y, 10, 31),
        descriptionHindi: 'प्रकाश का महापर्व। लक्ष्मी-गणेश पूजा और दीप जलाएं।',
        descriptionEnglish: 'Festival of lights. Worship Lakshmi-Ganesha and light diyas.',
        type: 'Festival', emoji: '🪔',
      ),

      // ── November ──
      HinduHolidayEntity(
        id: 'govardhan_puja_$y', nameHindi: 'गोवर्धन पूजा', nameEnglish: 'Govardhan Puja',
        date: DateTime(y, 11, 1),
        descriptionHindi: 'भगवान कृष्ण ने गोवर्धन पर्वत उठाया। अन्नकूट का उत्सव।',
        descriptionEnglish: 'Lord Krishna lifted Govardhan mountain. Annakut festival.',
        type: 'Festival', emoji: '⛰️',
      ),
      HinduHolidayEntity(
        id: 'bhai_dooj_$y', nameHindi: 'भाई दूज', nameEnglish: 'Bhai Dooj',
        date: DateTime(y, 11, 2),
        descriptionHindi: 'भाई-बहन के प्रेम का पर्व। बहन भाई को तिलक करती है।',
        descriptionEnglish: 'Festival of sibling love. Sister applies tilak on brother.',
        type: 'Festival', emoji: '👫',
      ),
      HinduHolidayEntity(
        id: 'chhath_puja_$y', nameHindi: 'छठ पूजा', nameEnglish: 'Chhath Puja',
        date: DateTime(y, 11, 5),
        descriptionHindi: 'सूर्य देव की पूजा। बिहार और पूर्वी भारत का प्रमुख पर्व।',
        descriptionEnglish: 'Worship of Sun God. Major festival of Bihar and Eastern India.',
        type: 'Festival', emoji: '☀️',
      ),
      HinduHolidayEntity(
        id: 'dev_uthani_ekadashi_$y', nameHindi: 'देव उठानी एकादशी', nameEnglish: 'Dev Uthani Ekadashi',
        date: DateTime(y, 11, 12),
        descriptionHindi: 'भगवान विष्णु के जागने का दिन। तुलसी विवाह।',
        descriptionEnglish: 'Day Lord Vishnu wakes up. Tulsi Vivah.',
        type: 'Ekadashi', emoji: '🕉️',
      ),
      HinduHolidayEntity(
        id: 'kartik_purnima_$y', nameHindi: 'कार्तिक पूर्णिमा', nameEnglish: 'Kartik Purnima',
        date: DateTime(y, 11, 15),
        descriptionHindi: 'कार्तिक मास की पूर्णिमा। गंगा स्नान और दीपदान शुभ।',
        descriptionEnglish: 'Full moon of Kartik month. Ganga bathing and lamp offering is auspicious.',
        type: 'Festival', emoji: '🌕',
      ),

      // ── December ──
      HinduHolidayEntity(
        id: 'gita_jayanti_$y', nameHindi: 'गीता जयंती', nameEnglish: 'Gita Jayanti',
        date: DateTime(y, 12, 11),
        descriptionHindi: 'श्रीमद्भगवद्गीता का अवतरण दिवस।',
        descriptionEnglish: 'Day of revelation of Shrimad Bhagavad Gita.',
        type: 'Festival', emoji: '📖',
      ),
      HinduHolidayEntity(
        id: 'vivah_panchami_$y', nameHindi: 'विवाह पंचमी', nameEnglish: 'Vivah Panchami',
        date: DateTime(y, 12, 5),
        descriptionHindi: 'भगवान राम और माता सीता के विवाह का दिन।',
        descriptionEnglish: 'Wedding anniversary of Lord Ram and Mata Sita.',
        type: 'Festival', emoji: '💒',
      ),
    ];
  }

  /// Get Vikram Samvat year from Gregorian year
  static int getVikramSamvat(DateTime date) {
    // Vikram Samvat is ~57 years ahead of Gregorian
    // New year starts in Chaitra (March-April)
    if (date.month >= 4 || (date.month == 3 && date.day >= 22)) {
      return date.year + 57;
    }
    return date.year + 56;
  }

  /// Get Shaka Samvat year
  static int getShakaSamvat(DateTime date) {
    if (date.month >= 4 || (date.month == 3 && date.day >= 22)) {
      return date.year - 78;
    }
    return date.year - 79;
  }
}

