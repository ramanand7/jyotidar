import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/rashi_setup/presentation/pages/rashi_setup_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/rashifal/presentation/pages/rashifal_detail_page.dart';
import '../../features/panchang/presentation/pages/panchang_page.dart';
import '../../features/calendar/presentation/pages/hindu_calendar_page.dart';
import '../../features/calendar/presentation/pages/yearly_festivals_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/rashifal/presentation/bloc/rashifal_bloc.dart';
import '../../features/panchang/presentation/bloc/panchang_bloc.dart';

class AppRouter {
  static const String splash         = '/';
  static const String onboarding     = '/onboarding';
  static const String rashiSetup     = '/rashi-setup';
  static const String home           = '/home';
  static const String rashifalDetail = '/rashifal-detail';
  static const String panchang       = '/panchang';
  static const String hinduCalendar  = '/hindu-calendar';
  static const String yearlyFestivals = '/yearly-festivals';
  static const String settings       = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    final getIt = GetIt.instance;

    switch (routeSettings.name) {
      case splash:         return _build(const SplashPage(), routeSettings);
      case onboarding:     return _build(const OnboardingPage(), routeSettings);
      case rashiSetup:     return _build(const RashiSetupPage(), routeSettings);
      case home:           return _build(const HomePage(), routeSettings);
      case rashifalDetail:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        final rashiId = args?['rashiId'] ?? 'singh';
        return _build(
          BlocProvider(
            create: (_) => getIt<RashifalBloc>(),
            child: RashifalDetailPage(rashiId: rashiId),
          ),
          routeSettings,
        );
      case panchang:
        return _build(
          BlocProvider(
            create: (_) => getIt<PanchangBloc>(),
            child: const PanchangPage(),
          ),
          routeSettings,
        );
      case hinduCalendar:  return _build(const HinduCalendarPage(), routeSettings);
      case yearlyFestivals: return _build(const YearlyFestivalsPage(), routeSettings);
      case settings:       return _build(const SettingsPage(), routeSettings);
      default:             return _build(const SplashPage(), routeSettings);
    }
  }

  static PageRouteBuilder _build(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
        child: child,
      ),
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
