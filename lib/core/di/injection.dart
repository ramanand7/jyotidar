import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api.dart';
import '../api/supabase_api_service.dart';
import '../data/data_source_factory.dart';
import '../usecases/rashifal_usecases.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/rashifal/presentation/bloc/rashifal_bloc.dart';
import '../../features/panchang/presentation/bloc/panchang_bloc.dart';
import '../../features/rashi_setup/presentation/bloc/rashi_setup_bloc.dart';
import '../../features/calendar/presentation/bloc/calendar_bloc.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);

  // Register API components
  getIt.registerLazySingleton<JyotishApiService>(() => JyotishApiService());
  getIt.registerLazySingleton<LocalCacheManager>(
    () => LocalCacheManager(getIt<SharedPreferences>()),
  );

  // Register Daily Sync Service — single daily API call orchestrator
  getIt.registerLazySingleton<DailySyncService>(
    () => DailySyncService(
      api: getIt<JyotishApiService>(),
      cache: getIt<LocalCacheManager>(),
    ),
  );

  // Register Data Source Factory (manages switching between mock and API based on FeatureFlags)
  getIt.registerLazySingleton<DataSourceFactory>(
    () => DataSourceFactory(getIt<SharedPreferences>()),
  );

  // Register Repository (uses factory to get appropriate implementation based on FeatureFlags.useApiData)
  getIt.registerLazySingleton<RashifalRepository>(
    () => getIt<DataSourceFactory>().getRepository(),
  );

  // Register Use Cases
  getIt.registerFactory(
    () => GetTodayRashifalUseCase(getIt<RashifalRepository>()),
  );
  getIt.registerFactory(
    () => GetRashifalDetailUseCase(getIt<RashifalRepository>()),
  );
  getIt.registerFactory(
    () => GetTodayPanchangUseCase(getIt<RashifalRepository>()),
  );
  getIt.registerFactory(
    () => GetHolidaysUseCase(getIt<RashifalRepository>()),
  );
  getIt.registerFactory(
    () => SaveUserRashiUseCase(getIt<RashifalRepository>()),
  );
  getIt.registerFactory(
    () => GetUserRashiUseCase(getIt<RashifalRepository>()),
  );

  // Register Blocs
  getIt.registerFactory<SettingsBloc>(
    () => SettingsBloc(getIt<SharedPreferences>()),
  );
  getIt.registerFactory<HomeBloc>(() => HomeBloc());
  getIt.registerFactory<RashifalBloc>(
    () => RashifalBloc(
      getTodayRashifalUseCase: getIt<GetTodayRashifalUseCase>(),
      getRashifalDetailUseCase: getIt<GetRashifalDetailUseCase>(),
    ),
  );
  getIt.registerFactory<PanchangBloc>(
    () => PanchangBloc(
      getTodayPanchangUseCase: getIt<GetTodayPanchangUseCase>(),
    ),
  );
  getIt.registerFactory<RashiSetupBloc>(() => RashiSetupBloc());
  getIt.registerFactory<CalendarBloc>(() => CalendarBloc());
}


