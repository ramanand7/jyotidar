import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/api/daily_sync_service.dart';
import 'core/di/injection.dart';
import 'core/l10n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url:     'https://nrutmccfiyrtsrdtcjhz.supabase.co',  // ← your URL
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5ydXRtY2NmaXlydHNyZHRjamh6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkxNzExMTAsImV4cCI6MjA5NDc0NzExMH0.HWjaTBv6rYB8TXsS_me3-2Tw6fZbcF6LESnSuK-W2qY',           // ← your anon key
  );


  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await configureDependencies();
  runApp(const RashifalApp());
}

class RashifalApp extends StatefulWidget {
  const RashifalApp({super.key});

  @override
  State<RashifalApp> createState() => _RashifalAppState();
}

class _RashifalAppState extends State<RashifalApp> with WidgetsBindingObserver {
  /// Date key (YYYY-MM-DD) the app was last actively foregrounded on.
  /// If we resume after midnight, we trigger a sync to fetch the new day's data.
  String _lastActiveDate = _todayKey();

  static String _todayKey() {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final today = _todayKey();
      if (today != _lastActiveDate) {
        // Day rolled over while app was backgrounded — fetch new day's bundle
        debugPrint('[App] day rolled over $_lastActiveDate -> $today, syncing');
        _lastActiveDate = today;
        // Fire-and-forget — UI will react via repository cache reads
        getIt<DailySyncService>().syncTodayIfNeeded();
      }
    }
  }

  ThemeMode _resolveThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SettingsBloc>()..add(const SettingsLoadEvent()),
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final settings = state is SettingsLoaded
              ? state.settings
              : const AppSettings();
          final locale = Locale(settings.languageCode);
          final themeMode = _resolveThemeMode(settings.themeMode);

          // Update system UI overlay based on theme
          final isDark = themeMode == ThemeMode.dark ||
              (themeMode == ThemeMode.system &&
                  MediaQuery.platformBrightnessOf(context) == Brightness.dark);
          SystemChrome.setSystemUIOverlayStyle(
            SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
            ),
          );

          return MaterialApp(
            title: 'Jyotish Darshan',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('hi'),
              Locale('en'),
            ],
            onGenerateRoute: AppRouter.onGenerateRoute,
            initialRoute: AppRouter.splash,
          );
        },
      ),
    );
  }
}


