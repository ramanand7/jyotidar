import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/hindu_calendar_data.dart';
import '../bloc/calendar_bloc.dart';
import '../widgets/calendar_grid_widget.dart';
import '../widgets/calendar_day_bottom_sheet.dart';
import '../widgets/month_festivals_widget.dart';

class HinduCalendarPage extends StatelessWidget {
  final bool isEmbedded;
  const HinduCalendarPage({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CalendarBloc()..add(const CalendarInitEvent()),
      child: _HinduCalendarView(isEmbedded: isEmbedded),
    );
  }
}

class _HinduCalendarView extends StatefulWidget {
  final bool isEmbedded;
  const _HinduCalendarView({this.isEmbedded = false});

  @override
  State<_HinduCalendarView> createState() => _HinduCalendarViewState();
}

class _HinduCalendarViewState extends State<_HinduCalendarView> {
  late PageController _pageController;
  static const int _totalPages = 12; // current year only

  // All 12 pages map to Jan–Dec of the current year.
  int _pageForMonth(int year, int month) => month - 1;
  int _yearForPage(int page) => DateTime.now().year;
  int _monthForPage(int page) => page + 1;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _pageController = PageController(
      initialPage: _pageForMonth(now.year, now.month),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final body = BlocBuilder<CalendarBloc, CalendarState>(
      builder: (context, state) {
        return CustomScrollView(
          slivers: [
            _buildSliverAppBar(context, state, l, cs, isDark),
            SliverToBoxAdapter(
              child: _buildHinduInfoBanner(context, state, l, cs, isDark),
            ),
            SliverToBoxAdapter(
              child: _buildCalendarPageView(context, state),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: MonthFestivalsWidget(
                  festivals: state.monthFestivals,
                  monthTitle: _getMonthTitle(state, l),
                ),
              ),
            ),
            // ── Yearly Festivals Navigation Button ──
            SliverToBoxAdapter(
              child: _buildYearlyFestivalsButton(context, l, cs, isDark),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: UpcomingFestivalsWidget(
                  festivals: state.upcomingFestivals,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 40),
            ),
          ],
        );
      },
    );

    if (widget.isEmbedded) {
      return body;
    }

    return Scaffold(body: body);
  }

  void _showDayBottomSheet(BuildContext context, CalendarDayInfo dayInfo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, scrollController) => CalendarDayBottomSheet(
          date: dayInfo.date,
          festivals: dayInfo.festivals,
          scrollController: scrollController,
        ),
      ),
    );
  }

  Widget _buildYearlyFestivalsButton(
      BuildContext context, AppLocalizations l, ColorScheme cs, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: GestureDetector(
        onTap: () => Navigator.of(context).pushNamed(AppRouter.yearlyFestivals),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [AppTheme.saffron.withValues(alpha: 0.15), AppTheme.gold.withValues(alpha: 0.08)]
                  : [AppTheme.saffron.withValues(alpha: 0.1), AppTheme.gold.withValues(alpha: 0.05)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.saffron.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('🗓️', style: TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.viewYearlyFestivals,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.isHindi
                          ? 'सभी त्योहार महीनेवार देखें'
                          : 'See all festivals organized by month',
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppTheme.saffron,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, CalendarState state,
      AppLocalizations l, ColorScheme cs, bool isDark) {
    final monthNames = l.isHindi
        ? [
            'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
            'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
          ]
        : [
            'January', 'February', 'March', 'April', 'May', 'June',
            'July', 'August', 'September', 'October', 'November', 'December'
          ];

    return SliverAppBar(
      pinned: true,
      expandedHeight: 0,
      automaticallyImplyLeading: false,
      backgroundColor: isDark ? AppTheme.nightSky : const Color(0xFFFFF8F0),
      leading: widget.isEmbedded
          ? Builder(
              builder: (ctx) => IconButton(
                icon: Icon(Icons.menu_rounded, color: cs.onSurface, size: 22),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            )
          : IconButton(
              icon: Icon(Icons.arrow_back_ios, color: cs.onSurface, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
      title: GestureDetector(
        onTap: () => _goToToday(context),
        child: Column(
          children: [
            Text(
              l.hinduCalendar,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: cs.onSurface,
              ),
            ),
            Text(
              '${monthNames[state.currentMonth - 1]} ${state.currentYear}',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.saffron,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.saffron.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.today, color: AppTheme.saffron, size: 20),
          ),
          onPressed: () => _goToToday(context),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: _buildMonthNavigator(context, state, l, cs, monthNames),
      ),
    );
  }

  Widget _buildMonthNavigator(BuildContext context, CalendarState state,
      AppLocalizations l, ColorScheme cs, List<String> monthNames) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavButton(
            icon: Icons.chevron_left,
            onTap: state.currentMonth > 1
                ? () => _navigateMonth(context, state, -1)
                : null,
          ),
          Expanded(
            child: Center(
              child: Text(
                '${monthNames[state.currentMonth - 1]} ${state.currentYear}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),
          _NavButton(
            icon: Icons.chevron_right,
            onTap: state.currentMonth < 12
                ? () => _navigateMonth(context, state, 1)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildHinduInfoBanner(BuildContext context, CalendarState state,
      AppLocalizations l, ColorScheme cs, bool isDark) {
    final date = DateTime(state.currentYear, state.currentMonth, 15);
    final hinduMonthIdx = _getHinduMonthIndex(date);
    final vikramSamvat = HinduCalendarDataSource.getVikramSamvat(date);
    final shakaSamvat = HinduCalendarDataSource.getShakaSamvat(date);

    final hinduMonthHi = HinduCalendarDataSource.hinduMonthsHindi[hinduMonthIdx];
    final hinduMonthEn = HinduCalendarDataSource.hinduMonths[hinduMonthIdx];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppTheme.saffron.withValues(alpha: 0.12), AppTheme.cardBg]
              : [AppTheme.saffron.withValues(alpha: 0.08), const Color(0xFFFFF8F0)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          const Text('🕉️', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.isHindi ? hinduMonthHi : hinduMonthEn,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.saffron,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  l.isHindi
                      ? 'विक्रम संवत $vikramSamvat | शक संवत $shakaSamvat'
                      : 'Vikram Samvat $vikramSamvat | Shaka Samvat $shakaSamvat',
                  style: TextStyle(
                    fontSize: 10,
                    color: cs.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (state.monthFestivals.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.saffron.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🎊', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 4),
                  Text(
                    '${state.monthFestivals.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.saffron,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCalendarPageView(BuildContext context, CalendarState state) {
    // Fixed height: always use 6 rows (max possible) to prevent pixel overflow during swipe
    // 6 rows * 64px per row + 44 for headers + 8 spacing = 432
    const gridHeight = 6 * 64.0 + 44 + 8;

    return SizedBox(
      height: gridHeight,
      child: PageView.builder(
        controller: _pageController,
        itemCount: _totalPages,
        onPageChanged: (page) {
          final y = _yearForPage(page);
          final m = _monthForPage(page);
          context.read<CalendarBloc>().add(CalendarMonthChangedEvent(y, m));
        },
        itemBuilder: (_, page) {
          final y = _yearForPage(page);
          final m = _monthForPage(page);

          Map<DateTime, CalendarDayInfo> monthData;
          if (y == state.currentYear && m == state.currentMonth) {
            monthData = state.monthData;
          } else {
            // For non-current pages compute locally; festivals overlay applied on BLoC load
            monthData = HinduCalendarDataSource.getMonthData(y, m);
          }

          return CalendarGridWidget(
            year: y,
            month: m,
            selectedDate: state.selectedDate,
            monthData: monthData,
            onDateSelected: (date) {
              context.read<CalendarBloc>().add(CalendarDateSelectedEvent(date));
              // Get best available day info and show panchang bottom sheet
              final bloc = context.read<CalendarBloc>();
              final dayInfo = bloc.getDayInfo(date);
              _showDayBottomSheet(context, dayInfo);
            },
          );
        },
      ),
    );
  }

  void _navigateMonth(BuildContext context, CalendarState state, int delta) {
    final newMonth = (state.currentMonth + delta).clamp(1, 12);
    _pageController.animateToPage(
      newMonth - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goToToday(BuildContext context) {
    final now = DateTime.now();
    final page = _pageForMonth(now.year, now.month);
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    context.read<CalendarBloc>().add(const CalendarGoToTodayEvent());
  }

  String _getMonthTitle(CalendarState state, AppLocalizations l) {
    final monthNamesHi = [
      'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
      'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
    ];
    final monthNamesEn = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return l.isHindi
        ? monthNamesHi[state.currentMonth - 1]
        : monthNamesEn[state.currentMonth - 1];
  }

  int _getHinduMonthIndex(DateTime date) {
    final m = date.month;
    final d = date.day;
    if ((m == 3 && d >= 22) || (m == 4 && d <= 20)) return 0;
    if ((m == 4 && d >= 21) || (m == 5 && d <= 20)) return 1;
    if ((m == 5 && d >= 21) || (m == 6 && d <= 20)) return 2;
    if ((m == 6 && d >= 21) || (m == 7 && d <= 21)) return 3;
    if ((m == 7 && d >= 22) || (m == 8 && d <= 21)) return 4;
    if ((m == 8 && d >= 22) || (m == 9 && d <= 21)) return 5;
    if ((m == 9 && d >= 22) || (m == 10 && d <= 21)) return 6;
    if ((m == 10 && d >= 22) || (m == 11 && d <= 20)) return 7;
    if ((m == 11 && d >= 21) || (m == 12 && d <= 20)) return 8;
    if ((m == 12 && d >= 21) || (m == 1 && d <= 19)) return 9;
    if ((m == 1 && d >= 20) || (m == 2 && d <= 17)) return 10;
    return 11;
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _NavButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.saffron.withValues(alpha: enabled ? 0.1 : 0.04),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: AppTheme.saffron.withValues(alpha: enabled ? 1.0 : 0.25),
          size: 22,
        ),
      ),
    );
  }
}
