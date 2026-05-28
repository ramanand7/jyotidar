# 🚀 Quick Setup — Jyotish Darshan

## Step 1 — Open in Android Studio
File → Open → select the `jyotish_darshan` folder

## Step 2 — Set SDK paths
Android Studio will auto-detect Flutter SDK if plugin is installed.
If not, edit `android/local.properties`:
```
flutter.sdk=/path/to/your/flutter
sdk.dir=/path/to/your/android/sdk
```
On Mac typically:
```
flutter.sdk=/Users/<you>/flutter
sdk.dir=/Users/<you>/Library/Android/sdk
```
On Windows typically:
```
flutter.sdk=C:\flutter
sdk.dir=C:\Users\<you>\AppData\Local\Android\Sdk
```

## Step 3 — Get dependencies
Open Terminal in Android Studio and run:
```bash
flutter pub get
```

## Step 4 — Run
Press the green ▶ Run button or:
```bash
flutter run
```

## ✅ Requirements
- Flutter 3.10+ (`flutter --version` to check)
- Android Studio Hedgehog or newer
- Android emulator API 21+ or physical device
- Dart SDK 3.0+

## 🎨 App Flow
Splash → Onboarding → Rashi Setup → Home

The app starts with a 3-second cosmic splash, then 3-slide onboarding,
then rashi setup (know/don't know), then the main home screen.

## 📝 Notes
- All data is currently MOCK — see `lib/core/data/mock_data_repository.dart`
- User rashi is hardcoded as 'singh' in `home_page.dart` line 17
  Change to your rashi_id to test: mesh, vrishabh, mithun, kark, singh,
  kanya, tula, vrishchik, dhanu, makar, kumbh, meen
- To swap real API: replace `MockRashifalRepositoryImpl` in `injection.dart`
