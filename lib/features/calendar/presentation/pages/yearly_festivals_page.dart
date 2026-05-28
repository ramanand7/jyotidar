import 'package:flutter/material.dart';
import '../../../../core/api/jyotish_api_service.dart';
import '../../../../core/entities/rashi_entity.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/hindu_calendar_data.dart';

class YearlyFestivalsPage extends StatefulWidget {
  const YearlyFestivalsPage({super.key});

  @override
  State<YearlyFestivalsPage> createState() => _YearlyFestivalsPageState();
}

class _YearlyFestivalsPageState extends State<YearlyFestivalsPage> {
  final int _selectedYear = DateTime.now().year;
  bool _isLoading = false;
  List<HinduHolidayEntity> _festivals = [];
  final _api = JyotishApiService();

  @override
  void initState() {
    super.initState();
    _loadFestivals(_selectedYear);
  }

  Future<void> _loadFestivals(int year) async {
    setState(() => _isLoading = true);

    try {
      final response = await _api.getFestivals(year: year);
      if (response.success &&
          response.data != null &&
          response.data!.totalCount > 0) {
        final entities = response.data!.toEntities();
        if (mounted) {
          setState(() {
            _festivals = entities;
            _isLoading = false;
          });
        }
        return;
      }
    } catch (_) {
      // Fall through to static data
    }

    // Fallback: use algorithmic static data
    final staticFestivals = HinduCalendarDataSource.getAllFestivalsForYear(year);
    if (mounted) {
      setState(() {
        _festivals = staticFestivals;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Group by month
    final Map<int, List<HinduHolidayEntity>> monthMap = {};
    for (final f in _festivals) {
      monthMap.putIfAbsent(f.date.month, () => []);
      monthMap[f.date.month]!.add(f);
    }
    for (final list in monthMap.values) {
      list.sort((a, b) => a.date.compareTo(b.date));
    }

    final monthNamesHi = [
      'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
      'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
    ];
    final monthNamesEn = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final monthEmojis = [
      '❄️', '🌸', '🎨', '🏹', '☮️', '🌊',
      '🕉️', '🐍', '🐘', '🪔', '☀️', '📖'
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            pinned: true,
            expandedHeight: 0,
            backgroundColor: isDark ? AppTheme.nightSky : const Color(0xFFFFF8F0),
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios, color: cs.onSurface, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Column(
              children: [
                Text(
                  l.yearlyFestivals,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: cs.onSurface,
                  ),
                ),
                Text(
                  '$_selectedYear',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.saffron,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Loading indicator
          if (_isLoading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.saffron),
                ),
              ),
            )
          else ...[
            // Year summary header
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    const Text('🕉️', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.allFestivalsYear(_selectedYear),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.saffron,
                            ),
                          ),
                          Text(
                            l.isHindi
                                ? 'विक्रम संवत ${HinduCalendarDataSource.getVikramSamvat(DateTime(_selectedYear, 4, 1))}'
                                : 'Vikram Samvat ${HinduCalendarDataSource.getVikramSamvat(DateTime(_selectedYear, 4, 1))}',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.saffron.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🎊', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 4),
                          Text(
                            '${_festivals.length}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.saffron,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Month-wise festival sections
            for (int m = 1; m <= 12; m++) ...[
              if (monthMap.containsKey(m) && monthMap[m]!.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _MonthHeader(
                    monthName: l.isHindi ? monthNamesHi[m - 1] : monthNamesEn[m - 1],
                    emoji: monthEmojis[m - 1],
                    festivalCount: monthMap[m]!.length,
                    cs: cs,
                    isDark: isDark,
                    l: l,
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _YearlyFestivalCard(
                      festival: monthMap[m]![i],
                      isLast: i == monthMap[m]!.length - 1,
                      l: l,
                      cs: cs,
                      theme: theme,
                    ),
                    childCount: monthMap[m]!.length,
                  ),
                ),
              ] else ...[
                SliverToBoxAdapter(
                  child: _MonthHeader(
                    monthName: l.isHindi ? monthNamesHi[m - 1] : monthNamesEn[m - 1],
                    emoji: monthEmojis[m - 1],
                    festivalCount: 0,
                    cs: cs,
                    isDark: isDark,
                    l: l,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Text(
                      l.noFestivals,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurface.withValues(alpha: 0.4),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  final String monthName;
  final String emoji;
  final int festivalCount;
  final ColorScheme cs;
  final bool isDark;
  final AppLocalizations l;

  const _MonthHeader({
    required this.monthName,
    required this.emoji,
    required this.festivalCount,
    required this.cs,
    required this.isDark,
    required this.l,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppTheme.gold.withValues(alpha: 0.1), Colors.transparent]
              : [AppTheme.gold.withValues(alpha: 0.06), Colors.transparent],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              monthName,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: festivalCount > 0
                  ? AppTheme.saffron.withValues(alpha: 0.12)
                  : cs.onSurface.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              l.monthFestivalCount(festivalCount),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: festivalCount > 0
                    ? AppTheme.saffron
                    : cs.onSurface.withValues(alpha: 0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _YearlyFestivalCard extends StatelessWidget {
  final HinduHolidayEntity festival;
  final bool isLast;
  final AppLocalizations l;
  final ColorScheme cs;
  final ThemeData theme;

  const _YearlyFestivalCard({
    required this.festival,
    required this.isLast,
    required this.l,
    required this.cs,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final festDate = DateTime(festival.date.year, festival.date.month, festival.date.day);
    final daysLeft = festDate.difference(today).inDays;
    final isPast = daysLeft < 0;
    final isToday = daysLeft == 0;

    final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final dayNames = l.isHindi
        ? ['रवि', 'सोम', 'मंगल', 'बुध', 'गुरु', 'शुक्र', 'शनि']
        : ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final dayName = dayNames[festival.date.weekday % 7];
    final dateStr = '${festival.date.day} ${monthNames[festival.date.month - 1]}';

    String statusText() {
      if (isToday) return l.today;
      if (daysLeft == 1) return l.tomorrow;
      if (daysLeft > 0) return l.daysLeft(daysLeft);
      return l.isHindi ? 'बीत चुका' : 'Passed';
    }

    return Opacity(
      opacity: isPast ? 0.5 : 1.0,
      child: Container(
        margin: EdgeInsets.fromLTRB(16, 0, 16, isLast ? 0 : 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isToday
              ? AppTheme.saffron.withValues(alpha: 0.08)
              : cs.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isToday
                ? AppTheme.saffron.withValues(alpha: 0.3)
                : theme.dividerColor,
          ),
        ),
        child: Row(
          children: [
            // Emoji
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _typeColor(festival.type).withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Center(child: Text(festival.emoji, style: const TextStyle(fontSize: 20))),
            ),
            const SizedBox(width: 12),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.isHindi ? festival.nameHindi : festival.nameEnglish,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.isHindi ? festival.descriptionHindi : festival.descriptionEnglish,
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.6),
                      height: 1.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Date and status
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$dayName, $dateStr',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: isToday
                        ? AppTheme.saffron.withValues(alpha: 0.15)
                        : isPast
                            ? cs.onSurface.withValues(alpha: 0.06)
                            : daysLeft <= 7
                                ? AppTheme.gold.withValues(alpha: 0.12)
                                : _typeColor(festival.type).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusText(),
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: isToday
                          ? AppTheme.saffron
                          : isPast
                              ? cs.onSurface.withValues(alpha: 0.4)
                              : daysLeft <= 7
                                  ? AppTheme.gold
                                  : _typeColor(festival.type),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: _typeColor(festival.type).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    festival.type,
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      color: _typeColor(festival.type),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'Festival':
        return AppTheme.saffron;
      case 'Vrat':
        return Colors.green;
      case 'Ekadashi':
        return Colors.purple;
      case 'National':
        return Colors.blue;
      default:
        return AppTheme.saffron;
    }
  }
}
