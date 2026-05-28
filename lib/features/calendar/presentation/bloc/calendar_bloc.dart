import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/api/jyotish_api_service.dart';
import '../../../../core/entities/rashi_entity.dart';
import '../../data/hindu_calendar_data.dart';

// ── Events ──
abstract class CalendarEvent extends Equatable {
  const CalendarEvent();
  @override
  List<Object?> get props => [];
}

class CalendarInitEvent extends CalendarEvent {
  const CalendarInitEvent();
}

class CalendarMonthChangedEvent extends CalendarEvent {
  final int year;
  final int month;
  const CalendarMonthChangedEvent(this.year, this.month);
  @override
  List<Object?> get props => [year, month];
}

class CalendarDateSelectedEvent extends CalendarEvent {
  final DateTime date;
  const CalendarDateSelectedEvent(this.date);
  @override
  List<Object?> get props => [date];
}

class CalendarGoToTodayEvent extends CalendarEvent {
  const CalendarGoToTodayEvent();
}

// ── State ──
class CalendarState extends Equatable {
  final int currentYear;
  final int currentMonth;
  final DateTime selectedDate;
  final Map<DateTime, CalendarDayInfo> monthData;
  final CalendarDayInfo? selectedDayInfo;
  final List<HinduHolidayEntity> monthFestivals;
  final List<HinduHolidayEntity> upcomingFestivals;
  final bool isLoading;

  const CalendarState({
    required this.currentYear,
    required this.currentMonth,
    required this.selectedDate,
    this.monthData = const {},
    this.selectedDayInfo,
    this.monthFestivals = const [],
    this.upcomingFestivals = const [],
    this.isLoading = false,
  });

  CalendarState copyWith({
    int? currentYear,
    int? currentMonth,
    DateTime? selectedDate,
    Map<DateTime, CalendarDayInfo>? monthData,
    CalendarDayInfo? selectedDayInfo,
    List<HinduHolidayEntity>? monthFestivals,
    List<HinduHolidayEntity>? upcomingFestivals,
    bool? isLoading,
  }) {
    return CalendarState(
      currentYear: currentYear ?? this.currentYear,
      currentMonth: currentMonth ?? this.currentMonth,
      selectedDate: selectedDate ?? this.selectedDate,
      monthData: monthData ?? this.monthData,
      selectedDayInfo: selectedDayInfo ?? this.selectedDayInfo,
      monthFestivals: monthFestivals ?? this.monthFestivals,
      upcomingFestivals: upcomingFestivals ?? this.upcomingFestivals,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        currentYear, currentMonth, selectedDate,
        monthData, selectedDayInfo, monthFestivals,
        upcomingFestivals, isLoading,
      ];
}

// ── BLoC ──
class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  final JyotishApiService _api;

  // Festival cache keyed by year — avoids repeated API calls
  final Map<int, List<HinduHolidayEntity>> _festivalCache = {};

  CalendarBloc({JyotishApiService? api})
      : _api = api ?? JyotishApiService(),
        super(CalendarState(
          currentYear: DateTime.now().year,
          currentMonth: DateTime.now().month,
          selectedDate: DateTime(
              DateTime.now().year, DateTime.now().month, DateTime.now().day),
        )) {
    on<CalendarInitEvent>(_onInit);
    on<CalendarMonthChangedEvent>(_onMonthChanged);
    on<CalendarDateSelectedEvent>(_onDateSelected);
    on<CalendarGoToTodayEvent>(_onGoToToday);
  }

  Future<void> _onInit(
      CalendarInitEvent event, Emitter<CalendarState> emit) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    await _loadMonth(emit, now.year, now.month, today);
  }

  Future<void> _onMonthChanged(
      CalendarMonthChangedEvent event, Emitter<CalendarState> emit) async {
    final now = DateTime.now();
    // Restrict to current year only — ignore navigation to other years.
    if (event.year != now.year) return;
    final today = DateTime(now.year, now.month, now.day);
    final selected = (event.year == today.year && event.month == today.month)
        ? today
        : DateTime(event.year, event.month, 1);
    await _loadMonth(emit, event.year, event.month, selected);
  }

  void _onDateSelected(
      CalendarDateSelectedEvent event, Emitter<CalendarState> emit) {
    final date = DateTime(event.date.year, event.date.month, event.date.day);
    final dayInfo = state.monthData[date];
    emit(state.copyWith(
      selectedDate: date,
      selectedDayInfo: dayInfo,
    ));
  }

  Future<void> _onGoToToday(
      CalendarGoToTodayEvent event, Emitter<CalendarState> emit) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    await _loadMonth(emit, now.year, now.month, today);
  }

  Future<void> _loadMonth(
      Emitter<CalendarState> emit, int year, int month, DateTime selected) async {
    emit(state.copyWith(isLoading: true));

    // Step 1: compute local algorithmic calendar data
    final monthData = HinduCalendarDataSource.getMonthData(year, month);

    // Step 2: fetch or get cached festivals for this year
    final yearFestivals = await _getYearFestivals(year);

    // Step 3: overlay API festivals onto calendar day info
    final updatedMonthData = _overlayFestivals(monthData, yearFestivals);

    // Step 4: filter month festivals and upcoming festivals
    final monthFestivals = yearFestivals
        .where((f) => f.date.year == year && f.date.month == month)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final upcomingFestivals = _buildUpcoming(yearFestivals, year);

    final selectedDayInfo = updatedMonthData[selected];

    emit(state.copyWith(
      currentYear: year,
      currentMonth: month,
      selectedDate: selected,
      monthData: updatedMonthData,
      selectedDayInfo: selectedDayInfo,
      monthFestivals: monthFestivals,
      upcomingFestivals: upcomingFestivals,
      isLoading: false,
    ));
  }

  /// Returns festivals for a year from cache or API (falls back to static data).
  Future<List<HinduHolidayEntity>> _getYearFestivals(int year) async {
    if (_festivalCache.containsKey(year)) {
      return _festivalCache[year]!;
    }

    try {
      final response = await _api.getFestivals(year: year);
      if (response.success &&
          response.data != null &&
          response.data!.totalCount > 0) {
        final entities = response.data!.toEntities();
        _festivalCache[year] = entities;
        return entities;
      }
    } catch (_) {
      // Silently fall through to static data
    }

    // Fall back to algorithmic static data
    final staticFestivals = HinduCalendarDataSource.getAllFestivalsForYear(year);
    _festivalCache[year] = staticFestivals;
    return staticFestivals;
  }

  /// Returns the CalendarDayInfo for a given date using cached festivals.
  /// Used externally (e.g., bottom sheet) to get accurate day info.
  CalendarDayInfo getDayInfo(DateTime date) {
    final key = DateTime(date.year, date.month, date.day);
    if (state.monthData.containsKey(key)) {
      return state.monthData[key]!;
    }
    // Compute algorithmically with any cached festivals for that year
    final info = HinduCalendarDataSource.getDayInfo(date);
    final cached = _festivalCache[date.year];
    if (cached != null) {
      final dayFestivals = cached
          .where((f) =>
              f.date.year == date.year &&
              f.date.month == date.month &&
              f.date.day == date.day)
          .toList();
      if (dayFestivals.isNotEmpty) {
        return info.copyWith(festivals: dayFestivals);
      }
    }
    return info;
  }

  /// Overlays API festival data onto locally computed CalendarDayInfo map.
  Map<DateTime, CalendarDayInfo> _overlayFestivals(
    Map<DateTime, CalendarDayInfo> monthData,
    List<HinduHolidayEntity> festivals,
  ) {
    if (festivals.isEmpty) return monthData;

    // Build date→festivals lookup
    final festByDate = <String, List<HinduHolidayEntity>>{};
    for (final f in festivals) {
      final key = '${f.date.year}-${f.date.month}-${f.date.day}';
      festByDate.putIfAbsent(key, () => []).add(f);
    }

    return monthData.map((date, info) {
      final key = '${date.year}-${date.month}-${date.day}';
      final dayFestivals = festByDate[key];
      if (dayFestivals == null) return MapEntry(date, info);
      return MapEntry(date, info.copyWith(festivals: dayFestivals));
    });
  }

  /// Returns up to 15 upcoming festivals from today across current and next year.
  List<HinduHolidayEntity> _buildUpcoming(
      List<HinduHolidayEntity> yearFestivals, int year) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final all = <HinduHolidayEntity>[...yearFestivals];

    // Add next year's festivals (from cache or static)
    final nextYear = year + 1;
    if (_festivalCache.containsKey(nextYear)) {
      all.addAll(_festivalCache[nextYear]!);
    } else {
      all.addAll(HinduCalendarDataSource.getAllFestivalsForYear(nextYear));
    }

    all.sort((a, b) => a.date.compareTo(b.date));
    return all
        .where((f) => !f.date.isBefore(today))
        .take(15)
        .toList();
  }
}
