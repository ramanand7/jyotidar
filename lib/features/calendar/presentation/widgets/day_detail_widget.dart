import 'package:flutter/material.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/hindu_calendar_data.dart';

class DayDetailWidget extends StatelessWidget {
  final CalendarDayInfo dayInfo;

  const DayDetailWidget({super.key, required this.dayInfo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final date = dayInfo.date;
    final weekdayNames = l.isHindi
        ? HinduCalendarDataSource.varaNamesHindi
        : HinduCalendarDataSource.varaNames;
    final weekday = weekdayNames[date.weekday % 7];

    final monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final monthNamesHi = [
      'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
      'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
    ];

    final dateStr = l.isHindi
        ? '${date.day} ${monthNamesHi[date.month - 1]} ${date.year}'
        : '${date.day} ${monthNames[date.month - 1]} ${date.year}';

    final vikramSamvat = HinduCalendarDataSource.getVikramSamvat(date);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppTheme.saffron.withValues(alpha: 0.1), AppTheme.cardBg]
              : [AppTheme.saffron.withValues(alpha: 0.05), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.saffron.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.saffron.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date header
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppTheme.saffron,
                  borderRadius: BorderRadius.circular(14),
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
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$weekday, $dateStr',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.isHindi
                          ? '${dayInfo.hinduMonthHindi} | विक्रम संवत $vikramSamvat'
                          : '${dayInfo.hinduMonth} | Vikram Samvat $vikramSamvat',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.saffron,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Panchang details grid
          _buildPanchangGrid(context, l, cs, isDark),

          // Sunrise/Sunset row
          const SizedBox(height: 12),
          _buildSunTimesRow(context, l, cs),

          // Festivals
          if (dayInfo.festivals.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildFestivalsList(context, l, cs, isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildPanchangGrid(
      BuildContext context, AppLocalizations l, ColorScheme cs, bool isDark) {
    final items = [
      _PanchangItem(
        icon: '🌙',
        label: l.tithi,
        value: l.isHindi ? dayInfo.tithiHindi : dayInfo.tithi,
        subValue: l.isHindi ? dayInfo.pakshaHindi : dayInfo.paksha,
      ),
      _PanchangItem(
        icon: '⭐',
        label: l.nakshatra,
        value: l.isHindi ? dayInfo.nakshatraHindi : dayInfo.nakshatra,
        subValue: null,
      ),
      _PanchangItem(
        icon: '🕉️',
        label: l.yoga,
        value: l.isHindi ? dayInfo.yogaHindi : dayInfo.yoga,
        subValue: null,
      ),
      _PanchangItem(
        icon: '📿',
        label: l.karana,
        value: l.isHindi ? dayInfo.karanaHindi : dayInfo.karana,
        subValue: null,
      ),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        return Container(
          width: (MediaQuery.of(context).size.width - 72) / 2,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDark
                ? cs.surface.withValues(alpha: 0.5)
                : cs.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Text(item.icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 10,
                        color: cs.onSurface.withValues(alpha: 0.5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      item.value,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    if (item.subValue != null)
                      Text(
                        item.subValue!,
                        style: TextStyle(
                          fontSize: 10,
                          color: AppTheme.saffron,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSunTimesRow(
      BuildContext context, AppLocalizations l, ColorScheme cs) {
    return Row(
      children: [
        Expanded(
          child: _SunTimeChip(
            icon: '🌅',
            label: l.sunrise,
            time: dayInfo.sunrise,
            cs: cs,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SunTimeChip(
            icon: '🌇',
            label: l.sunset,
            time: dayInfo.sunset,
            cs: cs,
          ),
        ),
      ],
    );
  }

  Widget _buildFestivalsList(
      BuildContext context, AppLocalizations l, ColorScheme cs, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('🎊', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              l.isHindi ? 'आज के त्योहार / विशेष' : "Today's Festivals / Special",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...dayInfo.festivals.map((f) => Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.saffron.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.saffron.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                children: [
                  Text(f.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.isHindi ? f.nameHindi : f.nameEnglish,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l.isHindi ? f.descriptionHindi : f.descriptionEnglish,
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.6),
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _typeColor(f.type).withValues(alpha: 0.15),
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

class _PanchangItem {
  final String icon;
  final String label;
  final String value;
  final String? subValue;

  const _PanchangItem({
    required this.icon,
    required this.label,
    required this.value,
    this.subValue,
  });
}

class _SunTimeChip extends StatelessWidget {
  final String icon;
  final String label;
  final String time;
  final ColorScheme cs;

  const _SunTimeChip({
    required this.icon,
    required this.label,
    required this.time,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: AppTheme.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  color: cs.onSurface.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                time,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

