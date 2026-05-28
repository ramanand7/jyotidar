# 🕉️ Jyotish Darshan — ज्योतिष दर्शन

> **Production-Grade Daily Rashifal & Hindu Calendar App**  
> Flutter + BLoC + Clean Architecture

---

## 📱 App Screenshots Overview

| Screen | Description |
|--------|-------------|
| Splash | Cosmic starfield animation with 🕉 logo |
| Onboarding | 3-slide intro with Hindi/English toggle |
| Rashi Setup | Know / Don't Know Rashi flow with DOB calculator |
| Home | Daily rashifal hero card + scores + panchang + festivals |
| All Rashifal | 12-rashi grid with score rings |
| Detail | Full prediction + bilingual tips + remedy |
| Panchang | Tithi, Nakshatra, Yoga, Muhurta, Rahukaal |
| Calendar | Hindu festivals timeline with countdown |
| Settings | Language, Rashi, Notifications |

---

## 🏗️ Architecture

```
lib/
├── main.dart                        ← App entry + MaterialApp
├── core/
│   ├── constants/app_constants.dart ← All string keys, API endpoints
│   ├── data/
│   │   ├── mock_data_repository.dart     ← Static mock data (swap → API)
│   │   └── mock_repository_impl.dart     ← Repository impl (mock)
│   ├── di/injection.dart            ← GetIt dependency injection
│   ├── entities/rashi_entity.dart   ← Domain models (pure Dart)
│   ├── l10n/app_localizations.dart  ← Hindi/English strings
│   ├── router/app_router.dart       ← Named route navigation
│   ├── theme/app_theme.dart         ← Dark cosmic theme + colors
│   ├── usecases/rashifal_usecases.dart ← Domain use cases + repository interface
│   └── widgets/shared_widgets.dart  ← Reusable shimmer, error, buttons
│
└── features/
    ├── splash/                      ← Animated cosmic splash
    ├── onboarding/                  ← 3-step onboarding
    ├── rashi_setup/                 ← Rashi selection / DOB calculation
    │   └── presentation/bloc/       ← RashiSetupBloc
    ├── home/                        ← Main daily dashboard
    │   └── presentation/bloc/       ← HomeBloc
    ├── rashifal/                    ← All-rashi grid + detail
    │   └── presentation/bloc/       ← RashifalBloc
    ├── panchang/                    ← Daily panchang
    ├── calendar/                    ← Hindu holidays calendar
    └── settings/                   ← Settings + SettingsBloc
```

### Clean Architecture Layers

```
Presentation (BLoC + Pages)
        ↕
   Domain (UseCases + Entities)
        ↕
   Data (Repository Impl + Mock/API)
```

---

## 🚀 Setup Instructions

### 1. Clone & Install

```bash
git clone <your-repo>
cd rashifal_app
flutter pub get
```

### 2. Add Assets

Create these folders and add placeholder files:
```
assets/
├── icons/       ← app_icon.png (1024x1024 for iOS/Android)
├── images/      ← bg_stars.png, mandala.png
├── lottie/      ← stars.json, loading.json
├── data/        ← holidays.json (optional)
└── fonts/
    ├── Poppins-Regular.ttf
    ├── Poppins-Medium.ttf
    ├── Poppins-SemiBold.ttf
    ├── Poppins-Bold.ttf
    ├── NotoSansDevanagari-Regular.ttf
    └── NotoSansDevanagari-Bold.ttf
```

Download fonts from Google Fonts:
- [Poppins](https://fonts.google.com/specimen/Poppins)
- [Noto Sans Devanagari](https://fonts.google.com/noto/specimen/Noto+Sans+Devanagari)

### 3. Generate App Icons

```bash
flutter pub run flutter_launcher_icons
```

### 4. Run

```bash
flutter run
```

---

## 🎨 Design System

### Colors
| Token | Hex | Usage |
|-------|-----|-------|
| `saffron` | `#FF6B00` | Primary CTA, accents |
| `gold` | `#FFD700` | Panchang, special |
| `nightSky` | `#070D14` | Background |
| `cardBg` | `#12192A` | Cards |
| `starWhite` | `#F0E6FF` | Primary text |
| `mutedText` | `#9B8AAF` | Secondary text |

### Each Rashi has its own color
```dart
AppTheme.rashiColors['mesh']    // #FF6B6B (Red - Aries)
AppTheme.rashiColors['singh']   // #FF8C42 (Gold - Leo)
AppTheme.rashiColors['meen']    // #80DEEA (Aqua - Pisces)
// ... all 12 rashis
```

---

## 🔄 Swapping Mock → Real API

### Step 1: Create API service with Dio + Retrofit

```dart
// lib/core/network/rashifal_api_service.dart
@RestApi(baseUrl: AppConstants.baseUrl)
abstract class RashifalApiService {
  factory RashifalApiService(Dio dio) = _RashifalApiService;

  @GET('/rashifal/today')
  Future<RashifalResponse> getTodayRashifal(@Query('rashi_id') String rashiId);

  @GET('/panchang/today')
  Future<PanchangResponse> getTodayPanchang();

  @GET('/holidays')
  Future<List<HolidayResponse>> getHolidays(@Query('year') int year);
}
```

### Step 2: Create DTO models

```dart
// lib/core/data/models/rashifal_model.dart
@freezed
class RashifalModel with _$RashifalModel {
  factory RashifalModel({
    required String rashiId,
    required String titleHindi,
    required String titleEnglish,
    // ... map all fields from API
  }) = _RashifalModel;

  factory RashifalModel.fromJson(Map<String, dynamic> json) =>
      _$RashifalModelFromJson(json);
}

// Extension to convert to entity
extension RashifalModelX on RashifalModel {
  RashifalEntity toEntity() => RashifalEntity(
    rashiId: rashiId,
    // ... map fields
  );
}
```

### Step 3: Create ApiRashifalRepositoryImpl

```dart
// lib/core/data/api_repository_impl.dart
class ApiRashifalRepositoryImpl implements RashifalRepository {
  final RashifalApiService _api;
  ApiRashifalRepositoryImpl(this._api);

  @override
  Future<Either<Failure, Map<String, RashifalEntity>>> getTodayRashifal() async {
    try {
      final responses = await Future.wait(
        AppConstants.rashiIds.map((id) => _api.getTodayRashifal(id))
      );
      return Right({
        for (var i = 0; i < AppConstants.rashiIds.length; i++)
          AppConstants.rashiIds[i]: responses[i].toEntity()
      });
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Network error'));
    }
  }
  // ... implement other methods
}
```

### Step 4: Update injection.dart

```dart
// In configureDependencies():
// BEFORE (mock):
getIt.registerLazySingleton<RashifalRepository>(
  () => MockRashifalRepositoryImpl(),
);

// AFTER (real API):
getIt.registerLazySingleton<Dio>(() => Dio(BaseOptions(baseUrl: AppConstants.baseUrl)));
getIt.registerLazySingleton<RashifalApiService>(() => RashifalApiService(getIt<Dio>()));
getIt.registerLazySingleton<RashifalRepository>(
  () => ApiRashifalRepositoryImpl(getIt<RashifalApiService>()),
);
```

---

## 📅 Rashi Calculation Logic

The app uses **Vedic Solar (Sayana) sign** calculation as default when birth time/place are unavailable:

```dart
// lib/core/data/mock_data_repository.dart → RashiCalculator
static String calculateRashiFromDOB(DateTime dob)
```

For **accurate Moon sign (Chandra Rashi)** calculation (which Vedic astrology primarily uses), integrate one of these APIs:

| API | Notes |
|-----|-------|
| [AstroAPI.com](https://astroapi.com) | Paid, accurate ephemeris |
| [Prokerala API](https://api.prokerala.com) | Free tier, good for panchang |
| [Astrology API](https://astrologyapi.com) | Popular, many endpoints |
| Swiss Ephemeris (local) | Open source, most accurate |

**API call structure (Moon sign):**
```dart
// POST /kundli/moon-sign
{
  "day": 15, "month": 8, "year": 1990,
  "hour": 14, "minute": 30,
  "latitude": 28.6139,     // Delhi
  "longitude": 77.2090,
  "timezone": 5.5
}
// Response: { "moon_sign": "Vrishabh", "moon_sign_id": 2 }
```

---

## 🔔 Push Notifications (Daily Reminder)

Add `flutter_local_notifications` to `pubspec.yaml`, then:

```dart
// lib/core/services/notification_service.dart
class NotificationService {
  static Future<void> scheduleDailyRashifal() async {
    await _plugin.zonedSchedule(
      AppConstants.dailyNotificationId,
      AppConstants.dailyNotificationTitle,
      AppConstants.dailyNotificationBody,
      _nextInstanceOf7AM(),
      // platform details...
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
```

---

## 🌐 Localization

Currently supports **Hindi (hi)** and **English (en)**.

To add more languages:
1. Add locale to `supportedLocales` in `main.dart`
2. Add translations to `AppLocalizations`
3. Add `Locale('bn')` for Bengali, etc.

---

## 📦 Key Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_bloc` | State management |
| `get_it` | Dependency injection |
| `dartz` | Functional programming (Either) |
| `equatable` | Value equality for BLoC states |
| `shared_preferences` | Local storage |
| `hive_flutter` | Fast local DB for caching |
| `dio` | HTTP client (for real API) |
| `google_fonts` | Poppins font |
| `flutter_animate` | Smooth animations |
| `shimmer` | Loading skeletons |

---

## 🗺️ Roadmap

- [ ] **Kundli / Birth Chart** — Full Vedic natal chart visualization
- [ ] **Weekly & Monthly Rashifal** — Extended predictions
- [ ] **Muhurta Calculator** — Auspicious time finder
- [ ] **Gem Recommendations** — Based on rashi + planets
- [ ] **Mantra Player** — Audio mantras per deity
- [ ] **Share Rashifal** — Share card to WhatsApp/Instagram
- [ ] **Widget** — Home screen rashifal widget (Android + iOS)
- [ ] **Dark/Light Mode Toggle**
- [ ] **Marathi/Bengali/Tamil** language support

---

## 🧑‍💻 Developer Notes

- All mock data is in `lib/core/data/mock_data_repository.dart`
- Rashi calculation is in `RashiCalculator` class in same file
- Colors per rashi: `AppTheme.rashiColors[rashiId]`
- User's rashi is currently hardcoded as `'singh'` in `home_page.dart` — wire up from `SharedPreferences` for production
- The `SettingsBloc` manages language + rashi globally

---

*Built with ❤️ for Vedic Astrology lovers*  
*ॐ नमः शिवाय 🙏*
# jyotidar
