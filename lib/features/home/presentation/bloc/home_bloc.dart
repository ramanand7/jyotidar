import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/api/daily_sync_service.dart';
import '../../../../core/data/mock_data_repository.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/entities/rashi_entity.dart';
import '../../../../core/usecases/rashifal_usecases.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override List<Object?> get props => [];
}
class HomeLoadEvent extends HomeEvent {
  final String rashiId;
  const HomeLoadEvent(this.rashiId);
  @override List<Object?> get props => [rashiId];
}
/// Reload from local cache (no network call).
class HomeRefreshEvent extends HomeEvent { const HomeRefreshEvent(); }
/// Pull-to-refresh: forces a re-fetch from the API, then reloads.
class HomeForceRefreshEvent extends HomeEvent { const HomeForceRefreshEvent(); }

abstract class HomeState extends Equatable {
  const HomeState();
  @override List<Object?> get props => [];
}
class HomeInitial extends HomeState { const HomeInitial(); }
class HomeLoading extends HomeState { const HomeLoading(); }
class HomeLoaded extends HomeState {
  final RashifalEntity myRashifal;
  final RashiEntity myRashi;
  final PanchangEntity panchang;
  final List<HinduHolidayEntity> upcomingHolidays;
  final Map<String, RashifalEntity> allRashifal;
  /// True when serving stale cache because today's sync failed (device offline).
  final bool isOffline;
  /// True when backend has no data seeded yet — app is showing mock/sample data.
  final bool isUsingMockData;
  const HomeLoaded({
    required this.myRashifal,
    required this.myRashi,
    required this.panchang,
    required this.upcomingHolidays,
    required this.allRashifal,
    this.isOffline = false,
    this.isUsingMockData = false,
  });
  @override List<Object?> get props => [myRashifal, myRashi, isOffline, isUsingMockData];
}
class HomeError extends HomeState {
  final String message;
  final bool isNetworkError;
  const HomeError(this.message, {this.isNetworkError = false});
  @override List<Object?> get props => [message, isNetworkError];
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetTodayRashifalUseCase _getTodayRashifal;
  final GetTodayPanchangUseCase _getTodayPanchang;
  final GetHolidaysUseCase _getHolidays;

  String? _currentRashiId;

  HomeBloc({
    GetTodayRashifalUseCase? getTodayRashifal,
    GetTodayPanchangUseCase? getTodayPanchang,
    GetHolidaysUseCase? getHolidays,
  })  : _getTodayRashifal = getTodayRashifal ?? getIt<GetTodayRashifalUseCase>(),
        _getTodayPanchang = getTodayPanchang ?? getIt<GetTodayPanchangUseCase>(),
        _getHolidays = getHolidays ?? getIt<GetHolidaysUseCase>(),
        super(const HomeInitial()) {
    on<HomeLoadEvent>(_onLoad);
    on<HomeRefreshEvent>(_onRefresh);
    on<HomeForceRefreshEvent>(_onForceRefresh);
  }

  Future<void> _onLoad(HomeLoadEvent e, Emitter<HomeState> emit) async {
    emit(const HomeLoading());
    _currentRashiId = e.rashiId;
    await _fetch(e.rashiId, emit);
  }

  Future<void> _onRefresh(HomeRefreshEvent e, Emitter<HomeState> emit) async {
    if (_currentRashiId != null) await _fetch(_currentRashiId!, emit);
  }

  /// Pull-to-refresh: bypass cache, force API fetch, then reload from cache.
  Future<void> _onForceRefresh(
    HomeForceRefreshEvent e,
    Emitter<HomeState> emit,
  ) async {
    final syncService = getIt<DailySyncService>();
    await syncService.forceSync();
    if (_currentRashiId != null) await _fetch(_currentRashiId!, emit);
  }

  Future<void> _fetch(String rashiId, Emitter<HomeState> emit) async {
    try {
      // All three calls read from local cache (populated by DailySyncService).
      final results = await Future.wait([
        _getTodayRashifal(),
        _getTodayPanchang(),
        _getHolidays(),
      ]);

      final rashifalResult = results[0] as dynamic;
      final panchangResult = results[1] as dynamic;
      final holidaysResult = results[2] as dynamic;

      // If any read failed, surface a typed error.
      if (rashifalResult.isLeft()) {
        final f = rashifalResult.fold((l) => l as Failure, (_) => const ServerFailure('?'));
        emit(_failureToState(f));
        return;
      }
      if (panchangResult.isLeft()) {
        final f = panchangResult.fold((l) => l as Failure, (_) => const ServerFailure('?'));
        emit(_failureToState(f));
        return;
      }

      final all = rashifalResult.fold(
        (_) => <String, RashifalEntity>{},
        (Map<String, RashifalEntity> r) => r,
      ) as Map<String, RashifalEntity>;
      final panchang = panchangResult.fold(
        (_) => null,
        (PanchangEntity p) => p,
      ) as PanchangEntity?;

      final my = all[rashiId];
      if (my == null) {
        emit(const HomeError('Rashi data not found in today\'s bundle'));
        return;
      }
      if (panchang == null) {
        emit(const HomeError('Panchang data not available'));
        return;
      }

      // Holidays are non-fatal — fall back to empty list if unavailable.
      final holidays = holidaysResult.fold(
        (_) => <HinduHolidayEntity>[],
        (List<HinduHolidayEntity> h) => h,
      ) as List<HinduHolidayEntity>;

      // Static rashi metadata (Hindi name, symbol, lord, element) is fixed
      // 12-entry lookup — not from API.
      final rashi = MockDataRepository.allRashis.firstWhere((r) => r.id == rashiId);

      // Filter to upcoming holidays within next 60 days
      final today = DateTime.now();
      final upcoming = holidays
          .where((h) => h.date.isAfter(today.subtract(const Duration(days: 1))))
          .where((h) => h.date.isBefore(today.add(const Duration(days: 60))))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      final isOffline = getIt<DailySyncService>().lastResult ==
          DailySyncResult.offlineWithStaleCache;
      final isUsingMockData = getIt<DailySyncService>().lastResult ==
          DailySyncResult.usingMockFallback;

      emit(HomeLoaded(
        myRashifal: my,
        myRashi: rashi,
        panchang: panchang,
        upcomingHolidays: upcoming,
        allRashifal: all,
        isOffline: isOffline,
        isUsingMockData: isUsingMockData,
      ));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  HomeState _failureToState(Failure f) {
    if (f is NetworkFailure || f is TimeoutFailure) {
      return HomeError(f.message, isNetworkError: true);
    }
    if (f is AuthFailure) {
      return HomeError('Authentication failed: ${f.message}');
    }
    if (f is RateLimitFailure) {
      return HomeError('Too many requests. Please try again later.');
    }
    if (f is NotFoundFailure) {
      return HomeError('Data not available: ${f.message}');
    }
    return HomeError(f.message);
  }
}

