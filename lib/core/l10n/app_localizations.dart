import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)
        ?? AppLocalizations(const Locale('hi'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  bool get isHindi => locale.languageCode == 'hi';

  // ── App ──
  String get appTitle         => isHindi ? 'ज्योतिष दर्शन' : 'Jyotish Darshan';
  String get appTagline       => isHindi ? 'आपके भविष्य का दिव्य दर्पण' : 'Divine Mirror of Your Future';

  // ── Nav / Drawer ──
  String get home             => isHindi ? 'होम' : 'Home';
  String get rashifal         => isHindi ? 'राशिफल' : 'Horoscope';
  String get panchang         => isHindi ? 'पंचांग' : 'Panchang';
  String get calendar         => isHindi ? 'कैलेंडर' : 'Calendar';
  String get settings         => isHindi ? 'सेटिंग्स' : 'Settings';

  // ── Home ──
  String get namaste          => isHindi ? 'नमस्ते 🙏' : 'Namaste 🙏';
  String get dailyForecast    => isHindi ? 'आपका दैनिक राशिफल' : 'Your daily cosmic forecast';
  String get readMore         => isHindi ? 'विस्तार से पढ़ें' : 'Read more';
  String get luckyNumber      => isHindi ? 'शुभ अंक' : 'Lucky Number';
  String get luckyColor       => isHindi ? 'शुभ रंग' : 'Lucky Color';
  String get compatibleRashi  => isHindi ? 'मित्र राशि' : 'Compatible';
  String get todayPanchang    => isHindi ? 'आज का पंचांग' : "Today's Panchang";
  String get viewFull         => isHindi ? 'पूरा देखें' : 'View Full';
  String get tipsAndRemedies  => isHindi ? '💡 आज के उपाय और सुझाव' : '💡 Tips & Remedies';
  String get todayRemedy      => isHindi ? '🙏 आज का उपाय' : "🙏 Today's Remedy";
  String get upcomingFestivals => isHindi ? 'आगामी त्योहार' : 'Upcoming Festivals';
  String get viewAll          => isHindi ? 'सभी देखें' : 'View All';
  String get allRashis        => isHindi ? 'सभी राशियाँ' : 'All Rashis';
  String get allRashisToday   => isHindi ? 'आज की सभी राशियाँ' : 'All Rashis Today';
  String get rashifalLabel    => isHindi ? 'राशिफल' : 'Horoscope';

  // ── Panchang ──
  String get tithi            => isHindi ? 'तिथि' : 'Tithi';
  String get nakshatra        => isHindi ? 'नक्षत्र' : 'Nakshatra';
  String get yoga             => isHindi ? 'योग' : 'Yoga';
  String get karana           => isHindi ? 'करण' : 'Karana';
  String get paksha           => isHindi ? 'पक्ष' : 'Paksha';
  String get sunrise          => isHindi ? 'सूर्योदय' : 'Sunrise';
  String get sunset           => isHindi ? 'सूर्यास्त' : 'Sunset';
  String get muhurta          => isHindi ? 'शुभ और अशुभ मुहूर्त' : 'Auspicious & Inauspicious Muhurta';
  String get auspicious       => isHindi ? '✅ शुभ मुहूर्त' : '✅ Auspicious';
  String get rahuKaal         => isHindi ? '❌ राहुकाल' : '❌ Rahu Kaal';
  String get gulikaKaal       => isHindi ? '⚠️ गुलिका काल' : '⚠️ Gulika Kaal';
  String get yamagandam       => isHindi ? '⚠️ यमगण्ड' : '⚠️ Yamagandam';
  String get maas             => isHindi ? 'मास' : 'Month';

  // ── Calendar ──
  String get hinduCalendar    => isHindi ? 'हिंदू कैलेंडर' : 'Hindu Calendar';
  String get today            => isHindi ? 'आज' : 'Today';
  String get tomorrow         => isHindi ? 'कल' : 'Tomorrow';
  String daysLeft(int d)      => isHindi ? '$d दिन बाद' : '$d days left';
  String daysShort(int d)     => isHindi ? '$d दिन' : '$d days';
  String get goToToday        => isHindi ? 'आज पर जाएं' : 'Go to Today';
  String get festivals        => isHindi ? 'त्योहार' : 'Festivals';
  String get monthlyFestivals => isHindi ? 'इस माह के त्योहार' : 'This Month\'s Festivals';
  String get noFestivals      => isHindi ? 'कोई त्योहार नहीं' : 'No Festivals';
  String get vikramSamvat     => isHindi ? 'विक्रम संवत' : 'Vikram Samvat';
  String get shakaSamvat      => isHindi ? 'शक संवत' : 'Shaka Samvat';

  // ── Yearly Festivals ──
  String get yearlyFestivals    => isHindi ? 'वार्षिक त्योहार' : 'Yearly Festivals';
  String allFestivalsYear(int y) => isHindi ? 'वर्ष $y के सभी त्योहार' : 'All Festivals of $y';
  String get viewYearlyFestivals => isHindi ? '📅 वार्षिक त्योहार सूची देखें' : '📅 View Yearly Festival List';
  String monthFestivalCount(int c) => isHindi ? '$c त्योहार' : '$c festivals';

  // ── Rashifal Detail ──
  String get detailedScores   => isHindi ? 'विस्तृत स्कोर' : 'Detailed Scores';
  String get luckyInfo        => isHindi ? 'शुभ जानकारी' : 'Lucky Information';
  String get todayTips        => isHindi ? '💡 आज के सुझाव' : "💡 Today's Tips";
  String get todayRemedyFull  => isHindi ? '🙏 आज का उपाय' : "🙏 Today's Remedy";
  String get health           => isHindi ? 'स्वास्थ्य' : 'Health';
  String get love             => isHindi ? 'प्रेम' : 'Love';
  String get career           => isHindi ? 'करियर' : 'Career';
  String get finance          => isHindi ? 'धन' : 'Finance';
  String get family           => isHindi ? 'परिवार' : 'Family';

  // ── Settings ──
  String get language         => isHindi ? 'भाषा' : 'Language';
  String get notifications    => isHindi ? 'सूचनाएं' : 'Notifications';
  String get changeRashi      => isHindi ? 'अपनी राशि बदलें' : 'Change Your Rashi';
  String get privacy          => isHindi ? 'गोपनीयता नीति' : 'Privacy Policy';
  String get theme            => isHindi ? 'थीम' : 'Theme';
  String get darkMode         => isHindi ? 'डार्क मोड' : 'Dark Mode';
  String get lightMode        => isHindi ? 'लाइट मोड' : 'Light Mode';

  // ── Onboarding ──
  String get next             => isHindi ? 'आगे बढ़ें' : 'Next';
  String get getStarted       => isHindi ? 'शुरू करें' : 'Get Started';
  String get skip             => isHindi ? 'छोड़ें' : 'Skip';

  // ── Rashi Setup ──
  String get chooseRashi      => isHindi ? 'अपनी राशि\nचुनें' : 'Choose Your\nRashi';
  String get chooseRashiSub   => isHindi ? 'अपनी राशि चुनें' : 'Select Your Rashi';
  String get yourName         => isHindi ? 'आपका नाम' : 'Your Name';
  String get enterName        => isHindi ? 'अपना नाम लिखें' : 'Enter your name';
  String get knowRashiQ       => isHindi ? 'क्या आप अपनी राशि जानते हैं?' : 'Do you know your Rashi?';
  String get yesKnow          => isHindi ? 'हाँ, मुझे पता है' : 'Yes, I know';
  String get noKnow           => isHindi ? 'नहीं, नहीं पता' : "No, I don't know";
  String get selectRashi      => isHindi ? 'अपनी राशि चुनें' : 'Select Your Rashi';
  String get birthDetails     => isHindi ? 'जन्म विवरण भरें' : 'Birth Details';
  String get calcRashi        => isHindi ? 'हम आपकी राशि की गणना करेंगे' : 'We will calculate your Rashi';
  String get dob              => isHindi ? 'जन्म तिथि' : 'Date of Birth';
  String get tob              => isHindi ? 'जन्म समय' : 'Time of Birth';
  String get pob              => isHindi ? 'जन्म स्थान' : 'Place of Birth';
  String get optional         => isHindi ? 'वैकल्पिक' : 'Optional';
  String get selectLabel      => isHindi ? 'चुनें' : 'Select';
  String get goHome           => isHindi ? 'आगे बढ़ें' : 'Continue';
  String get yourRashiIs      => isHindi ? 'आपकी राशि है' : 'Your Rashi is';

  // ── Error ──
  String get somethingWrong   => isHindi ? 'कुछ गलत हुआ' : 'Something went wrong';
  String get retry            => isHindi ? 'पुनः प्रयास' : 'Retry';
  String get loading          => isHindi ? 'लोड हो रहा है...' : 'Loading...';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['hi', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
