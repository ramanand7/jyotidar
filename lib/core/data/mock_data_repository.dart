import 'package:flutter/material.dart';
import '../entities/rashi_entity.dart';

/// Accurate Rashi calculation based on Moon sign (Vedic Jyotish)
/// Uses Sun sign approximation when birth time/place not available
/// For full accuracy: Moon sign calculation requires ephemeris data
class RashiCalculator {
  /// Calculate Rashi from date of birth (Solar approximation - Vedic)
  /// For accurate Moon sign, birth time & place are needed
  static String calculateRashiFromDOB(DateTime dob) {
    // Vedic Sun sign approximate dates (used when Moon sign not available)
    final month = dob.month;
    final day = dob.day;

    if ((month == 4 && day >= 14) || (month == 5 && day <= 14)) {
      return 'mesh'; // Aries
    } else if ((month == 5 && day >= 15) || (month == 6 && day <= 14)) {
      return 'vrishabh'; // Taurus
    } else if ((month == 6 && day >= 15) || (month == 7 && day <= 15)) {
      return 'mithun'; // Gemini
    } else if ((month == 7 && day >= 16) || (month == 8 && day <= 15)) {
      return 'kark'; // Cancer
    } else if ((month == 8 && day >= 16) || (month == 9 && day <= 15)) {
      return 'singh'; // Leo
    } else if ((month == 9 && day >= 16) || (month == 10 && day <= 15)) {
      return 'kanya'; // Virgo
    } else if ((month == 10 && day >= 16) || (month == 11 && day <= 14)) {
      return 'tula'; // Libra
    } else if ((month == 11 && day >= 15) || (month == 12 && day <= 14)) {
      return 'vrishchik'; // Scorpio
    } else if ((month == 12 && day >= 15) || (month == 1 && day <= 13)) {
      return 'dhanu'; // Sagittarius
    } else if ((month == 1 && day >= 14) || (month == 2 && day <= 12)) {
      return 'makar'; // Capricorn
    } else if ((month == 2 && day >= 13) || (month == 3 && day <= 13)) {
      return 'kumbh'; // Aquarius
    } else {
      return 'meen'; // Pisces
    }
  }
}

class MockDataRepository {
  static const List<RashiEntity> allRashis = [
    RashiEntity(
      id: 'mesh',
      nameHindi: 'मेष',
      nameEnglish: 'Aries',
      symbol: '♈',
      emoji: '🐏',
      lord: 'Mars',
      element: 'Fire',
      quality: 'Cardinal',
      number: 1,
    ),
    RashiEntity(
      id: 'vrishabh',
      nameHindi: 'वृषभ',
      nameEnglish: 'Taurus',
      symbol: '♉',
      emoji: '🐂',
      lord: 'Venus',
      element: 'Earth',
      quality: 'Fixed',
      number: 2,
    ),
    RashiEntity(
      id: 'mithun',
      nameHindi: 'मिथुन',
      nameEnglish: 'Gemini',
      symbol: '♊',
      emoji: '👫',
      lord: 'Mercury',
      element: 'Air',
      quality: 'Mutable',
      number: 3,
    ),
    RashiEntity(
      id: 'kark',
      nameHindi: 'कर्क',
      nameEnglish: 'Cancer',
      symbol: '♋',
      emoji: '🦀',
      lord: 'Moon',
      element: 'Water',
      quality: 'Cardinal',
      number: 4,
    ),
    RashiEntity(
      id: 'singh',
      nameHindi: 'सिंह',
      nameEnglish: 'Leo',
      symbol: '♌',
      emoji: '🦁',
      lord: 'Sun',
      element: 'Fire',
      quality: 'Fixed',
      number: 5,
    ),
    RashiEntity(
      id: 'kanya',
      nameHindi: 'कन्या',
      nameEnglish: 'Virgo',
      symbol: '♍',
      emoji: '👧',
      lord: 'Mercury',
      element: 'Earth',
      quality: 'Mutable',
      number: 6,
    ),
    RashiEntity(
      id: 'tula',
      nameHindi: 'तुला',
      nameEnglish: 'Libra',
      symbol: '♎',
      emoji: '⚖️',
      lord: 'Venus',
      element: 'Air',
      quality: 'Cardinal',
      number: 7,
    ),
    RashiEntity(
      id: 'vrishchik',
      nameHindi: 'वृश्चिक',
      nameEnglish: 'Scorpio',
      symbol: '♏',
      emoji: '🦂',
      lord: 'Mars',
      element: 'Water',
      quality: 'Fixed',
      number: 8,
    ),
    RashiEntity(
      id: 'dhanu',
      nameHindi: 'धनु',
      nameEnglish: 'Sagittarius',
      symbol: '♐',
      emoji: '🏹',
      lord: 'Jupiter',
      element: 'Fire',
      quality: 'Mutable',
      number: 9,
    ),
    RashiEntity(
      id: 'makar',
      nameHindi: 'मकर',
      nameEnglish: 'Capricorn',
      symbol: '♑',
      emoji: '🐐',
      lord: 'Saturn',
      element: 'Earth',
      quality: 'Cardinal',
      number: 10,
    ),
    RashiEntity(
      id: 'kumbh',
      nameHindi: 'कुम्भ',
      nameEnglish: 'Aquarius',
      symbol: '♒',
      emoji: '🏺',
      lord: 'Saturn',
      element: 'Air',
      quality: 'Fixed',
      number: 11,
    ),
    RashiEntity(
      id: 'meen',
      nameHindi: 'मीन',
      nameEnglish: 'Pisces',
      symbol: '♓',
      emoji: '🐟',
      lord: 'Jupiter',
      element: 'Water',
      quality: 'Mutable',
      number: 12,
    ),
  ];

  static Map<String, RashifalEntity> getTodayRashifal() {
    final today = DateTime.now();
    return {
      'mesh': RashifalEntity(
        rashiId: 'mesh',
        date: today,
        titleHindi: 'आज का दिन ऊर्जावान रहेगा',
        titleEnglish: 'An Energetic Day Awaits',
        predictionHindi:
            'आज मेष राशि के जातकों के लिए दिन बेहद शुभ रहेगा। आपकी कार्यक्षमता में वृद्धि होगी और आप अपने लक्ष्यों को प्राप्त करने में सफल रहेंगे। प्रेम जीवन में मधुरता आएगी। व्यापार में नए अवसर मिल सकते हैं। परिवार के साथ समय बिताएं।',
        predictionEnglish:
            'Today is highly auspicious for Aries natives. Your efficiency will increase and you will succeed in achieving your goals. Love life will be sweet and harmonious. New opportunities may emerge in business. Spend quality time with family.',
        luckyNumber: 9,
        luckyColor: 'Red',
        luckyColorHindi: 'लाल',
        compatibleRashi: 'singh',
        scores: const ScoreEntity(
          health: 85,
          love: 90,
          career: 78,
          finance: 72,
          family: 88,
          overall: 83,
        ),
        tipsHindi: [
          'सुबह सूर्य नमस्कार करें',
          'लाल वस्त्र धारण करना शुभ',
          'बड़ों का आशीर्वाद लें',
        ],
        tipsEnglish: [
          'Practice Surya Namaskar in morning',
          'Wearing red clothes is auspicious',
          'Seek blessings from elders',
        ],
        remedyHindi: 'मंगलवार को हनुमान जी को सिंदूर अर्पित करें',
        remedyEnglish: 'Offer sindoor to Hanuman ji on Tuesday',
      ),
      'vrishabh': RashifalEntity(
        rashiId: 'vrishabh',
        date: today,
        titleHindi: 'धन लाभ के योग हैं',
        titleEnglish: 'Financial Gains Indicated',
        predictionHindi:
            'वृषभ राशि के जातकों के लिए आज धन लाभ के योग बन रहे हैं। आपके रुके हुए कार्य आज पूर्ण होंगे। बिजनेस में नई डील हो सकती है। स्वास्थ्य का विशेष ध्यान रखें। प्रियजनों से मुलाकात हो सकती है।',
        predictionEnglish:
            'Financial gains are indicated for Taurus natives today. Your pending work will be completed. A new business deal may materialize. Pay special attention to health. Meeting with loved ones is likely.',
        luckyNumber: 6,
        luckyColor: 'Green',
        luckyColorHindi: 'हरा',
        compatibleRashi: 'kanya',
        scores: const ScoreEntity(
          health: 70,
          love: 82,
          career: 88,
          finance: 92,
          family: 75,
          overall: 81,
        ),
        tipsHindi: [
          'हरे रंग का उपयोग करें',
          'मीठा खाना खाएं',
          'नई योजनाएं बनाएं',
        ],
        tipsEnglish: [
          'Use green color today',
          'Have something sweet',
          'Make new plans',
        ],
        remedyHindi: 'शुक्रवार को माँ लक्ष्मी को सफेद फूल अर्पित करें',
        remedyEnglish: 'Offer white flowers to Mata Lakshmi on Friday',
      ),
      'mithun': RashifalEntity(
        rashiId: 'mithun',
        date: today,
        titleHindi: 'संवाद में सफलता मिलेगी',
        titleEnglish: 'Success in Communication',
        predictionHindi:
            'मिथुन राशि के जातकों के लिए आज संवाद और बुद्धि का दिन है। आपकी वाणी में प्रभाव रहेगा। नए संपर्क बनाने का यह उत्तम समय है। शिक्षा और ज्ञान के क्षेत्र में प्रगति होगी।',
        predictionEnglish:
            'Today is a day of communication and intellect for Gemini. Your words will carry great influence. It is an excellent time to make new contacts. Progress in education and knowledge sectors.',
        luckyNumber: 5,
        luckyColor: 'Yellow',
        luckyColorHindi: 'पीला',
        compatibleRashi: 'tula',
        scores: const ScoreEntity(
          health: 78,
          love: 75,
          career: 92,
          finance: 68,
          family: 80,
          overall: 79,
        ),
        tipsHindi: [
          'नई भाषा सीखें',
          'दोस्तों से मिलें',
          'किताबें पढ़ें',
        ],
        tipsEnglish: [
          'Learn something new',
          'Meet with friends',
          'Read books',
        ],
        remedyHindi: 'बुधवार को गणेश जी को दूर्वा अर्पित करें',
        remedyEnglish: 'Offer durva to Lord Ganesha on Wednesday',
      ),
      'kark': RashifalEntity(
        rashiId: 'kark',
        date: today,
        titleHindi: 'पारिवारिक सुख मिलेगा',
        titleEnglish: 'Family Happiness Awaits',
        predictionHindi:
            'कर्क राशि के जातकों के लिए आज पारिवारिक माहौल सुखद रहेगा। माता का विशेष स्नेह मिलेगा। घर में कोई शुभ समाचार आ सकता है। भावनात्मक रूप से आज आप बहुत अच्छा महसूस करेंगे।',
        predictionEnglish:
            'The family atmosphere will be pleasant for Cancer natives today. Special affection from mother. There may be auspicious news at home. Emotionally you will feel very good today.',
        luckyNumber: 2,
        luckyColor: 'White',
        luckyColorHindi: 'सफेद',
        compatibleRashi: 'vrishchik',
        scores: const ScoreEntity(
          health: 82,
          love: 88,
          career: 72,
          finance: 75,
          family: 95,
          overall: 82,
        ),
        tipsHindi: [
          'माँ का आशीर्वाद लें',
          'घर को साफ रखें',
          'चंद्रमा का ध्यान करें',
        ],
        tipsEnglish: [
          'Seek mother\'s blessings',
          'Keep home clean',
          'Meditate on the moon',
        ],
        remedyHindi: 'सोमवार को शिव जी को जल अर्पित करें',
        remedyEnglish: 'Offer water to Lord Shiva on Monday',
      ),
      'singh': RashifalEntity(
        rashiId: 'singh',
        date: today,
        titleHindi: 'नेतृत्व की चमक दिखेगी',
        titleEnglish: 'Leadership Qualities Shine',
        predictionHindi:
            'सिंह राशि के जातकों के लिए आज नेतृत्व और शक्ति का दिन है। आपका आत्मविश्वास चरम पर रहेगा। सरकारी कार्यों में सफलता मिलेगी। करियर में प्रमोशन की संभावना है।',
        predictionEnglish:
            'Today is a day of leadership and power for Leo natives. Your confidence will be at its peak. Success in government work. Promotion in career is possible.',
        luckyNumber: 1,
        luckyColor: 'Gold',
        luckyColorHindi: 'सोना',
        compatibleRashi: 'mesh',
        scores: const ScoreEntity(
          health: 90,
          love: 80,
          career: 95,
          finance: 85,
          family: 78,
          overall: 86,
        ),
        tipsHindi: [
          'सोने के रंग के वस्त्र पहनें',
          'आत्मविश्वास बनाए रखें',
          'नेतृत्व करें',
        ],
        tipsEnglish: [
          'Wear golden colored clothes',
          'Maintain confidence',
          'Take the lead',
        ],
        remedyHindi: 'रविवार को सूर्य देव को अर्घ्य दें',
        remedyEnglish: 'Offer Arghya to Sun God on Sunday',
      ),
      'kanya': RashifalEntity(
        rashiId: 'kanya',
        date: today,
        titleHindi: 'विश्लेषण शक्ति उच्च रहेगी',
        titleEnglish: 'Analytical Powers at Peak',
        predictionHindi:
            'कन्या राशि के जातकों के लिए आज बुद्धि और विश्लेषण का दिन है। कठिन समस्याओं के हल निकालने में आप सफल रहेंगे। स्वास्थ्य ध्यान दें। नौकरी में नई जिम्मेदारियाँ मिल सकती हैं।',
        predictionEnglish:
            'Today is a day of intellect and analysis for Virgo natives. You will succeed in solving difficult problems. Pay attention to health. New responsibilities may come at work.',
        luckyNumber: 5,
        luckyColor: 'Green',
        luckyColorHindi: 'हरा',
        compatibleRashi: 'vrishabh',
        scores: const ScoreEntity(
          health: 75,
          love: 72,
          career: 90,
          finance: 80,
          family: 82,
          overall: 80,
        ),
        tipsHindi: [
          'विवरण पर ध्यान दें',
          'स्वास्थ्य का ध्यान रखें',
          'समय का सदुपयोग करें',
        ],
        tipsEnglish: [
          'Pay attention to details',
          'Take care of health',
          'Use time wisely',
        ],
        remedyHindi: 'बुधवार को माँ दुर्गा की आराधना करें',
        remedyEnglish: 'Worship Mata Durga on Wednesday',
      ),
      'tula': RashifalEntity(
        rashiId: 'tula',
        date: today,
        titleHindi: 'संतुलन और सौंदर्य का दिन',
        titleEnglish: 'Day of Balance and Beauty',
        predictionHindi:
            'तुला राशि के जातकों के लिए आज सौंदर्य और कला का दिन है। रचनात्मक कार्यों में सफलता मिलेगी। प्रेम में नई ऊर्जा आएगी। साझेदारी में लाभ होगा।',
        predictionEnglish:
            'Today is a day of beauty and art for Libra natives. Success in creative work. New energy will come in love life. Partnership will be profitable.',
        luckyNumber: 6,
        luckyColor: 'Blue',
        luckyColorHindi: 'नीला',
        compatibleRashi: 'mithun',
        scores: const ScoreEntity(
          health: 80,
          love: 92,
          career: 78,
          finance: 82,
          family: 85,
          overall: 83,
        ),
        tipsHindi: [
          'कला और संगीत में रुचि लें',
          'साझेदारी को मजबूत करें',
          'संतुलन बनाए रखें',
        ],
        tipsEnglish: [
          'Take interest in art and music',
          'Strengthen partnerships',
          'Maintain balance',
        ],
        remedyHindi: 'शुक्रवार को माँ लक्ष्मी की पूजा करें',
        remedyEnglish: 'Worship Mata Lakshmi on Friday',
      ),
      'vrishchik': RashifalEntity(
        rashiId: 'vrishchik',
        date: today,
        titleHindi: 'रहस्य और शक्ति का दिन',
        titleEnglish: 'Day of Mystery and Power',
        predictionHindi:
            'वृश्चिक राशि के जातकों के लिए आज रहस्यमयी शक्तियाँ सक्रिय रहेंगी। आपकी अंतर्दृष्टि तीव्र रहेगी। छुपी हुई बातें सामने आ सकती हैं। शोध और गुप्त कार्यों में सफलता।',
        predictionEnglish:
            'Mysterious powers will be active for Scorpio natives today. Your intuition will be sharp. Hidden matters may come to light. Success in research and confidential work.',
        luckyNumber: 8,
        luckyColor: 'Maroon',
        luckyColorHindi: 'मरून',
        compatibleRashi: 'kark',
        scores: const ScoreEntity(
          health: 78,
          love: 85,
          career: 82,
          finance: 78,
          family: 72,
          overall: 79,
        ),
        tipsHindi: [
          'ध्यान और योग करें',
          'रहस्यों को सुलझाएं',
          'अंतर्मन की सुनें',
        ],
        tipsEnglish: [
          'Practice meditation and yoga',
          'Solve mysteries',
          'Listen to your inner self',
        ],
        remedyHindi: 'मंगलवार को भैरव जी की आराधना करें',
        remedyEnglish: 'Worship Bhairav ji on Tuesday',
      ),
      'dhanu': RashifalEntity(
        rashiId: 'dhanu',
        date: today,
        titleHindi: 'यात्रा और ज्ञान का योग',
        titleEnglish: 'Travel and Knowledge Indicated',
        predictionHindi:
            'धनु राशि के जातकों के लिए आज दूर की यात्रा या किसी विदेशी से संपर्क हो सकता है। उच्च शिक्षा में प्रगति होगी। आपका भाग्य आज प्रबल है।',
        predictionEnglish:
            'Long distance travel or contact with a foreigner is indicated for Sagittarius today. Progress in higher education. Your luck is strong today.',
        luckyNumber: 3,
        luckyColor: 'Purple',
        luckyColorHindi: 'बैंगनी',
        compatibleRashi: 'mesh',
        scores: const ScoreEntity(
          health: 85,
          love: 78,
          career: 80,
          finance: 88,
          family: 75,
          overall: 81,
        ),
        tipsHindi: [
          'नई जगह घूमने जाएं',
          'आशावादी रहें',
          'ज्ञान अर्जित करें',
        ],
        tipsEnglish: [
          'Visit a new place',
          'Stay optimistic',
          'Acquire knowledge',
        ],
        remedyHindi: 'गुरुवार को केले का दान करें',
        remedyEnglish: 'Donate bananas on Thursday',
      ),
      'makar': RashifalEntity(
        rashiId: 'makar',
        date: today,
        titleHindi: 'कठोर परिश्रम फल देगा',
        titleEnglish: 'Hard Work Will Bear Fruit',
        predictionHindi:
            'मकर राशि के जातकों के लिए आज मेहनत और लगन का दिन है। पुराने प्रयास आज फल देंगे। कैरियर में स्थिरता आएगी। वरिष्ठों का सहयोग मिलेगा।',
        predictionEnglish:
            'Today is a day of hard work and dedication for Capricorn natives. Old efforts will bear fruit. Career will stabilize. Support from seniors.',
        luckyNumber: 8,
        luckyColor: 'Black',
        luckyColorHindi: 'काला',
        compatibleRashi: 'vrishabh',
        scores: const ScoreEntity(
          health: 72,
          love: 75,
          career: 88,
          finance: 85,
          family: 80,
          overall: 80,
        ),
        tipsHindi: [
          'धैर्य रखें',
          'काम पर ध्यान दें',
          'बुजुर्गों का सम्मान करें',
        ],
        tipsEnglish: [
          'Be patient',
          'Focus on work',
          'Respect elders',
        ],
        remedyHindi: 'शनिवार को तेल का दान करें',
        remedyEnglish: 'Donate oil on Saturday',
      ),
      'kumbh': RashifalEntity(
        rashiId: 'kumbh',
        date: today,
        titleHindi: 'नवीन विचारों का उदय',
        titleEnglish: 'Rise of Innovative Ideas',
        predictionHindi:
            'कुम्भ राशि के जातकों के लिए आज नवाचार और मौलिकता का दिन है। आपके नए विचार सबको प्रभावित करेंगे। सामाजिक कार्यों में भागीदारी से लाभ होगा।',
        predictionEnglish:
            'Today is a day of innovation and originality for Aquarius natives. Your new ideas will impress everyone. Benefit from participating in social activities.',
        luckyNumber: 4,
        luckyColor: 'Blue',
        luckyColorHindi: 'नीला',
        compatibleRashi: 'mithun',
        scores: const ScoreEntity(
          health: 80,
          love: 78,
          career: 85,
          finance: 72,
          family: 82,
          overall: 79,
        ),
        tipsHindi: [
          'नए विचार अपनाएं',
          'समाज सेवा करें',
          'दोस्तों से सीखें',
        ],
        tipsEnglish: [
          'Embrace new ideas',
          'Do social service',
          'Learn from friends',
        ],
        remedyHindi: 'शनिवार को काले तिल का दान करें',
        remedyEnglish: 'Donate black sesame on Saturday',
      ),
      'meen': RashifalEntity(
        rashiId: 'meen',
        date: today,
        titleHindi: 'आध्यात्मिक जागृति का दिन',
        titleEnglish: 'Day of Spiritual Awakening',
        predictionHindi:
            'मीन राशि के जातकों के लिए आज आध्यात्मिकता और कल्पना का दिन है। आपकी संवेदनशीलता बढ़ेगी। कलात्मक कार्यों में असाधारण सफलता मिलेगी।',
        predictionEnglish:
            'Today is a day of spirituality and imagination for Pisces natives. Your sensitivity will increase. Extraordinary success in artistic pursuits.',
        luckyNumber: 3,
        luckyColor: 'Turquoise',
        luckyColorHindi: 'फिरोज़ी',
        compatibleRashi: 'kark',
        scores: const ScoreEntity(
          health: 75,
          love: 90,
          career: 72,
          finance: 70,
          family: 88,
          overall: 79,
        ),
        tipsHindi: [
          'ध्यान और प्रार्थना करें',
          'कला में समय लगाएं',
          'सपनों का अर्थ जानें',
        ],
        tipsEnglish: [
          'Meditate and pray',
          'Spend time in art',
          'Understand your dreams',
        ],
        remedyHindi: 'गुरुवार को पीले वस्त्र दान करें',
        remedyEnglish: 'Donate yellow clothes on Thursday',
      ),
    };
  }

  static PanchangEntity getTodayPanchang() {
    return PanchangEntity(
      date: DateTime.now(),
      tithi: 'Chaturthi',
      tithiHindi: 'चतुर्थी',
      nakshatra: 'Rohini',
      nakshatraHindi: 'रोहिणी',
      yoga: 'Siddha',
      yogaHindi: 'सिद्ध',
      karana: 'Bava',
      karanaHindi: 'बव',
      vara: 'Ravivara',
      varaHindi: 'रविवार',
      paksha: 'Shukla Paksha',
      pakshaHindi: 'शुक्ल पक्ष',
      month: 'Chaitra',
      monthHindi: 'चैत्र',
      sunriseTime: '06:28 AM',
      sunsetTime: '06:42 PM',
      auspiciousTime: '09:15 AM - 10:45 AM',
      inauspiciousTime: '12:00 PM - 01:30 PM',
      rahuKaalam: '04:30 PM - 06:00 PM',
      gulikaKaalam: '03:00 PM - 04:30 PM',
      yamagandam: '12:00 PM - 01:30 PM',
    );
  }

  static List<HinduHolidayEntity> getUpcomingHolidays() {
    final now = DateTime.now();
    return [
      HinduHolidayEntity(
        id: 'ram_navami',
        nameHindi: 'राम नवमी',
        nameEnglish: 'Ram Navami',
        date: DateTime(now.year, 4, 6),
        descriptionHindi: 'भगवान श्री राम का जन्मोत्सव। इस दिन व्रत रखना और रामायण का पाठ करना शुभ माना जाता है।',
        descriptionEnglish: 'The birth anniversary of Lord Shri Ram. Fasting and reading Ramayana on this day is considered auspicious.',
        type: 'Festival',
        emoji: '🏹',
      ),
      HinduHolidayEntity(
        id: 'hanuman_jayanti',
        nameHindi: 'हनुमान जयंती',
        nameEnglish: 'Hanuman Jayanti',
        date: DateTime(now.year, 4, 12),
        descriptionHindi: 'भगवान हनुमान का जन्मदिन। इस दिन हनुमान चालीसा का पाठ और लाल पुष्प अर्पित करना शुभ है।',
        descriptionEnglish: 'Birthday of Lord Hanuman. Reciting Hanuman Chalisa and offering red flowers is auspicious.',
        type: 'Festival',
        emoji: '🐒',
      ),
      HinduHolidayEntity(
        id: 'akshaya_tritiya',
        nameHindi: 'अक्षय तृतीया',
        nameEnglish: 'Akshaya Tritiya',
        date: DateTime(now.year, 4, 30),
        descriptionHindi: 'यह तिथि स्वयंसिद्ध मुहूर्त है। सोना खरीदना और दान करना इस दिन बेहद शुभ है।',
        descriptionEnglish: 'This date is an auspicious muhurta by itself. Buying gold and donating on this day is very auspicious.',
        type: 'Festival',
        emoji: '🌟',
      ),
      HinduHolidayEntity(
        id: 'buddha_purnima',
        nameHindi: 'बुद्ध पूर्णिमा',
        nameEnglish: 'Buddha Purnima',
        date: DateTime(now.year, 5, 12),
        descriptionHindi: 'भगवान बुद्ध का जन्मदिन। इस दिन दान, पूजा और ध्यान करना पुण्यकारी है।',
        descriptionEnglish: 'Birthday of Lord Buddha. Charity, worship and meditation on this day is meritorious.',
        type: 'Festival',
        emoji: '☮️',
      ),
      HinduHolidayEntity(
        id: 'nirjala_ekadashi',
        nameHindi: 'निर्जला एकादशी',
        nameEnglish: 'Nirjala Ekadashi',
        date: DateTime(now.year, 6, 11),
        descriptionHindi: 'साल की सबसे महत्वपूर्ण एकादशी। इस दिन जल भी नहीं पीते हुए व्रत रखा जाता है।',
        descriptionEnglish: 'The most important Ekadashi of the year. Fast is kept without even drinking water.',
        type: 'Ekadashi',
        emoji: '🙏',
      ),
      HinduHolidayEntity(
        id: 'guru_purnima',
        nameHindi: 'गुरु पूर्णिमा',
        nameEnglish: 'Guru Purnima',
        date: DateTime(now.year, 7, 10),
        descriptionHindi: 'गुरुओं को श्रद्धांजलि देने का पर्व। अपने गुरु का आशीर्वाद लें और उनकी पूजा करें।',
        descriptionEnglish: 'Festival to pay tribute to teachers and gurus. Seek blessings from your guru and worship them.',
        type: 'Festival',
        emoji: '🎓',
      ),
      HinduHolidayEntity(
        id: 'raksha_bandhan',
        nameHindi: 'रक्षा बंधन',
        nameEnglish: 'Raksha Bandhan',
        date: DateTime(now.year, 8, 19),
        descriptionHindi: 'भाई-बहन के प्रेम का पर्व। बहन भाई की कलाई पर राखी बांधती है और भाई उसकी रक्षा का वचन देता है।',
        descriptionEnglish: 'Festival of love between siblings. Sister ties rakhi on brother\'s wrist and brother promises to protect her.',
        type: 'Festival',
        emoji: '🪢',
      ),
      HinduHolidayEntity(
        id: 'janmashtami',
        nameHindi: 'जन्माष्टमी',
        nameEnglish: 'Janmashtami',
        date: DateTime(now.year, 8, 26),
        descriptionHindi: 'भगवान श्री कृष्ण का जन्मोत्सव। मध्यरात्रि में पूजा करके उनका जन्म मनाया जाता है।',
        descriptionEnglish: 'Birth anniversary of Lord Shri Krishna. His birth is celebrated by worshiping at midnight.',
        type: 'Festival',
        emoji: '🦚',
      ),
      HinduHolidayEntity(
        id: 'navratri',
        nameHindi: 'नवरात्रि',
        nameEnglish: 'Navratri',
        date: DateTime(now.year, 10, 2),
        descriptionHindi: 'माँ दुर्गा के नौ रूपों की नौ दिनों तक आराधना। व्रत और पूजा से सुख-समृद्धि प्राप्त होती है।',
        descriptionEnglish: 'Nine days of worship of nine forms of Mata Durga. Fasting and worship bring happiness and prosperity.',
        type: 'Festival',
        emoji: '🪔',
      ),
      HinduHolidayEntity(
        id: 'dussehra',
        nameHindi: 'दशहरा',
        nameEnglish: 'Dussehra',
        date: DateTime(now.year, 10, 11),
        descriptionHindi: 'भगवान राम द्वारा रावण के वध का दिन। बुराई पर अच्छाई की जीत का उत्सव।',
        descriptionEnglish: 'Day of Lord Ram\'s victory over Ravana. Celebration of the victory of good over evil.',
        type: 'Festival',
        emoji: '🔥',
      ),
      HinduHolidayEntity(
        id: 'diwali',
        nameHindi: 'दीपावली',
        nameEnglish: 'Diwali',
        date: DateTime(now.year, 10, 31),
        descriptionHindi: 'प्रकाश का महापर्व। माँ लक्ष्मी और श्री गणेश की पूजा करें और दीप जलाएं।',
        descriptionEnglish: 'The great festival of lights. Worship Mata Lakshmi and Lord Ganesha and light diyas.',
        type: 'Festival',
        emoji: '🪔',
      ),
      HinduHolidayEntity(
        id: 'makar_sankranti',
        nameHindi: 'मकर संक्रांति',
        nameEnglish: 'Makar Sankranti',
        date: DateTime(now.year + 1, 1, 14),
        descriptionHindi: 'सूर्य के मकर राशि में प्रवेश का उत्सव। इस दिन तिल-गुड़ का दान करना शुभ है।',
        descriptionEnglish: 'Festival of Sun entering Capricorn sign. Donating sesame and jaggery is auspicious on this day.',
        type: 'Festival',
        emoji: '🌞',
      ),
    ];
  }
}
