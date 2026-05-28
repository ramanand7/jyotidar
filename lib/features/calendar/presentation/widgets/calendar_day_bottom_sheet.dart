import 'package:flutter/material.dart';
import '../../../../core/api/jyotish_api_service.dart';
import '../../../../core/entities/rashi_entity.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/hindu_calendar_data.dart';

/// Shows accurate panchang fetched from Supabase + cached festival data.
/// Opened as a bottom sheet when the user taps a calendar date.
class CalendarDayBottomSheet extends StatefulWidget {
  final DateTime date;

  /// Festivals already loaded from CalendarBloc (DB or static fallback).
  final List<HinduHolidayEntity> festivals;

  /// Scroll controller from DraggableScrollableSheet — enables drag-to-expand.
  final ScrollController? scrollController;

  const CalendarDayBottomSheet({
    super.key,
    required this.date,
    required this.festivals,
    this.scrollController,
  });

  @override
  State<CalendarDayBottomSheet> createState() => _CalendarDayBottomSheetState();
}

class _CalendarDayBottomSheetState extends State<CalendarDayBottomSheet> {
  final _api = JyotishApiService();
  bool _isLoading = true;
  PanchangEntity? _panchang;
  bool _noData = false;

  @override
  void initState() {
    super.initState();
    _fetchPanchang();
  }

  Future<void> _fetchPanchang() async {
    try {
      final response = await _api.getCalendarDay(date: widget.date);
      if (!mounted) return;
      if (response.success && response.data != null) {
        setState(() {
          _isLoading = false;
          _panchang = response.data!.panchang.toEntity(widget.date);
        });
      } else {
        setState(() {
          _isLoading = false;
          _noData = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _isLoading = false; _noData = true; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.nightSky : const Color(0xFFFFF8F0),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 4),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.saffron.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateHeader(context, l, cs),
                  const SizedBox(height: 16),
                  if (_isLoading)
                    _buildLoadingSection(cs)
                  else if (_noData)
                    _buildNoDataSection(l, cs, isDark)
                  else
                    _buildPanchangSection(context, l, cs, isDark),
                  if (widget.festivals.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildFestivalsSection(l, cs, isDark, theme),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateHeader(
      BuildContext context, AppLocalizations l, ColorScheme cs) {
    final monthNamesEn = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final monthNamesHi = [
      'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
      'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
    ];
    final weekdayNames = l.isHindi
        ? HinduCalendarDataSource.varaNamesHindi
        : HinduCalendarDataSource.varaNames;

    final date = widget.date;
    final weekday = weekdayNames[date.weekday % 7];
    final month = l.isHindi
        ? monthNamesHi[date.month - 1]
        : monthNamesEn[date.month - 1];

    // Use API panchang for Hindu month + samvat when available
    final hindMonth = _panchang != null
        ? (l.isHindi ? _panchang!.monthHindi : _panchang!.month)
        : _computedHinduMonth(l);
    final vikramSamvat = _panchang?.date != null
        ? 0 // computed below from API
        : HinduCalendarDataSource.getVikramSamvat(date);
    final samvatDisplay = _panchang != null
        ? HinduCalendarDataSource.getVikramSamvat(date)
        : vikramSamvat;

    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppTheme.saffron,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.saffron.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '${date.day}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$weekday, $month ${date.year}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                l.isHindi
                    ? '$hindMonth • विक्रम संवत $samvatDisplay'
                    : '$hindMonth • Vikram Samvat $samvatDisplay',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.saffron,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSection(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('🕉️', 'पंचांग', 'Panchang'),
        const SizedBox(height: 10),
        Row(
          children: List.generate(2, (_) => Expanded(
            child: Container(
              height: 72,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: cs.onSurface.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          )),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(2, (_) => Expanded(
            child: Container(
              height: 72,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: cs.onSurface.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          )),
        ),
        const SizedBox(height: 20),
        Center(
          child: CircularProgressIndicator(
            color: AppTheme.saffron,
            strokeWidth: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildNoDataSection(
      AppLocalizations l, ColorScheme cs, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.onSurface.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          const Text('🕉️', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.isHindi
                      ? 'पंचांग उपलब्ध नहीं'
                      : 'Panchang Not Available',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.isHindi
                      ? 'इस तिथि का पंचांग डेटा अभी तक डेटाबेस में नहीं है।'
                      : 'Panchang data for this date is not yet in the database.',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.55),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanchangSection(BuildContext context, AppLocalizations l,
      ColorScheme cs, bool isDark) {
    final p = _panchang!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('🕉️', 'पंचांग विवरण', 'Panchang Details'),
        const SizedBox(height: 10),

        // Main 4-item panchang grid
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _panchangCell(context, cs, isDark, '🌙',
                l.tithi,
                l.isHindi ? p.tithiHindi : p.tithi,
                l.isHindi ? p.pakshaHindi : p.paksha),
            _panchangCell(context, cs, isDark, '⭐',
                l.nakshatra,
                l.isHindi ? p.nakshatraHindi : p.nakshatra,
                null),
            _panchangCell(context, cs, isDark, '🕉️',
                l.yoga,
                l.isHindi ? p.yogaHindi : p.yoga,
                null),
            _panchangCell(context, cs, isDark, '📿',
                l.karana,
                l.isHindi ? p.karanaHindi : p.karana,
                null),
          ],
        ),
        const SizedBox(height: 12),

        // Sunrise / Sunset
        Row(
          children: [
            Expanded(child: _sunChip('🌅', l.sunrise, p.sunriseTime, cs)),
            const SizedBox(width: 8),
            Expanded(child: _sunChip('🌇', l.sunset, p.sunsetTime, cs)),
          ],
        ),

        // Rahu Kaal / Gulika / Yamagandam if available
        if (p.rahuKaalam.isNotEmpty ||
            p.gulikaKaalam.isNotEmpty ||
            p.yamagandam.isNotEmpty) ...[
          const SizedBox(height: 12),
          _sectionTitle('⚠️', 'अशुभ समय', 'Inauspicious Times'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (p.rahuKaalam.isNotEmpty)
                _timeChip('राहु काल', 'Rahu Kaal', p.rahuKaalam, cs, Colors.red.shade400, l),
              if (p.gulikaKaalam.isNotEmpty)
                _timeChip('गुलिका काल', 'Gulika Kaal', p.gulikaKaalam, cs, Colors.orange.shade400, l),
              if (p.yamagandam.isNotEmpty)
                _timeChip('यमगण्ड', 'Yamagandam', p.yamagandam, cs, Colors.deepPurple.shade300, l),
            ],
          ),
        ],

        // Auspicious time if available
        if (p.auspiciousTime.isNotEmpty) ...[
          const SizedBox(height: 12),
          _sectionTitle('✅', 'शुभ मुहूर्त', 'Auspicious Time'),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Text('🌟', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(
                  p.auspiciousTime,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFestivalsSection(AppLocalizations l, ColorScheme cs,
      bool isDark, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('🎊', 'आज के त्योहार', "Today's Festivals"),
        const SizedBox(height: 10),
        ...widget.festivals.map((f) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.saffron.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppTheme.saffron.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _typeColor(f.type).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child:
                          Text(f.emoji, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.isHindi ? f.nameHindi : f.nameEnglish,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l.isHindi
                              ? f.descriptionHindi
                              : f.descriptionEnglish,
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.6),
                            height: 1.35,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: _typeColor(f.type).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      f.type,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: _typeColor(f.type),
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _panchangCell(BuildContext context, ColorScheme cs, bool isDark,
      String icon, String label, String value, String? sub) {
    return Container(
      width: (MediaQuery.of(context).size.width - 56) / 2,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? cs.surface.withValues(alpha: 0.5) : cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                      fontSize: 9,
                      color: cs.onSurface.withValues(alpha: 0.5),
                      fontWeight: FontWeight.w600,
                    )),
                Text(value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    )),
                if (sub != null && sub.isNotEmpty)
                  Text(sub,
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.saffron,
                        fontWeight: FontWeight.w500,
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sunChip(
      String icon, String label, String time, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                    fontSize: 9,
                    color: cs.onSurface.withValues(alpha: 0.5),
                    fontWeight: FontWeight.w600,
                  )),
              Text(time,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timeChip(String labelHi, String labelEn, String time,
      ColorScheme cs, Color color, AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.isHindi ? labelHi : labelEn,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String icon, String hi, String en) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 6),
        Text(
          l.isHindi ? hi : en,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  String _computedHinduMonth(AppLocalizations l) {
    final idx = _getHinduMonthIndex(widget.date);
    return l.isHindi
        ? HinduCalendarDataSource.hinduMonthsHindi[idx]
        : HinduCalendarDataSource.hinduMonths[idx];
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

  Color _typeColor(String type) {
    switch (type) {
      case 'Festival': return AppTheme.saffron;
      case 'Vrat':     return Colors.green;
      case 'Ekadashi': return Colors.purple;
      case 'National': return Colors.blue;
      default:         return AppTheme.saffron;
    }
  }
}
