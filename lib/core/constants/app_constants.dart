class AppConstants {
  AppConstants._();
  static const String kUserRashiId = 'user_rashi_id';
  static const String kUserName    = 'user_name';
  static const String kLanguageCode= 'language_code';
  static const String kOnboardingDone = 'onboarding_done';

  static const String baseUrl = 'https://api.jyotishdarshan.com/v1';

  static const List<String> rashiIds = [
    'mesh','vrishabh','mithun','kark','singh','kanya',
    'tula','vrishchik','dhanu','makar','kumbh','meen',
  ];

  static String scoreLabel(int score) {
    if (score >= 90) return 'उत्कृष्ट';
    if (score >= 75) return 'बहुत अच्छा';
    if (score >= 60) return 'अच्छा';
    if (score >= 45) return 'सामान्य';
    return 'सतर्क रहें';
  }
}
