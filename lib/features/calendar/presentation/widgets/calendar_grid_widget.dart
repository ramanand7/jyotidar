import 'package:flutter/material.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/hindu_calendar_data.dart';

class CalendarGridWidget extends StatelessWidget {
  final int year;
  final int month;
  final DateTime selectedDate;
  final Map<DateTime, CalendarDayInfo> monthData;
  final ValueChanged<DateTime> onDateSelected;

  const CalendarGridWidget({
    super.key,
    required this.year,
    required this.month,
    required this.selectedDate,
    required this.monthData,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final startWeekday = firstDay.weekday % 7; // 0=Sun

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final dayHeaders = l.isHindi
        ? HinduCalendarDataSource.varaNamesShortHindi
        : HinduCalendarDataSource.varaNamesShortEn;

    // Colors for day headers
    final sundayColor = Colors.red.shade400;
    final saturdayColor = Colors.blue.shade400;

    return Column(
      children: [
        // Day name headers
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: List.generate(7, (i) {
              Color headerColor;
              if (i == 0) {
                headerColor = sundayColor;
              } else if (i == 6) {
                headerColor = saturdayColor;
              } else {
                headerColor = cs.onSurface.withValues(alpha: 0.7);
              }
              return Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: i == 0
                        ? sundayColor.withValues(alpha: 0.08)
                        : i == 6
                            ? saturdayColor.withValues(alpha: 0.08)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    dayHeaders[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: headerColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 4),

        // Calendar grid
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _buildGrid(
            context, daysInMonth, startWeekday, today, isDark, cs, theme,
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(
    BuildContext context,
    int daysInMonth,
    int startWeekday,
    DateTime today,
    bool isDark,
    ColorScheme cs,
    ThemeData theme,
  ) {
    final totalCells = startWeekday + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return Column(
      children: List.generate(rows, (row) {
        return Row(
          children: List.generate(7, (col) {
            final cellIndex = row * 7 + col;
            final dayNum = cellIndex - startWeekday + 1;

            if (dayNum < 1 || dayNum > daysInMonth) {
              return Expanded(
                child: Container(
                  height: 60,
                  margin: const EdgeInsets.all(1.5),
                ),
              );
            }

            final date = DateTime(year, month, dayNum);
            final isToday = date == today;
            final isSelected = date == selectedDate;
            final info = monthData[date];
            final hasFestival = info?.hasFestival ?? false;
            final isSunday = col == 0;
            final isSaturday = col == 6;

            return Expanded(
              child: GestureDetector(
                onTap: () => onDateSelected(date),
                child: _DayCell(
                  dayNum: dayNum,
                  tithiHindi: info?.tithiHindi ?? '',
                  isToday: isToday,
                  isSelected: isSelected,
                  hasFestival: hasFestival,
                  isSunday: isSunday,
                  isSaturday: isSaturday,
                  isDark: isDark,
                  cs: cs,
                  theme: theme,
                ),
              ),
            );
          }),
        );
      }),
    );
  }
}

class _DayCell extends StatelessWidget {
  final int dayNum;
  final String tithiHindi;
  final bool isToday;
  final bool isSelected;
  final bool hasFestival;
  final bool isSunday;
  final bool isSaturday;
  final bool isDark;
  final ColorScheme cs;
  final ThemeData theme;

  const _DayCell({
    required this.dayNum,
    required this.tithiHindi,
    required this.isToday,
    required this.isSelected,
    required this.hasFestival,
    required this.isSunday,
    required this.isSaturday,
    required this.isDark,
    required this.cs,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor;
    if (isSunday) {
      textColor = Colors.red.shade400;
    } else if (isSaturday) {
      textColor = Colors.blue.shade400;
    } else {
      textColor = cs.onSurface;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 60,
      margin: const EdgeInsets.all(1.5),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.saffron.withValues(alpha: 0.15)
            : isToday
                ? AppTheme.gold.withValues(alpha: 0.08)
                : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected
              ? AppTheme.saffron
              : isToday
                  ? AppTheme.gold.withValues(alpha: 0.5)
                  : theme.dividerColor.withValues(alpha: 0.3),
          width: isSelected ? 2 : isToday ? 1.5 : 0.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Day number
          Text(
            '$dayNum',
            style: TextStyle(
              fontSize: isSelected ? 16 : 14,
              fontWeight: isToday || isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? AppTheme.saffron : textColor,
              height: 1.1,
            ),
          ),
          // Tithi in small text
          if (tithiHindi.isNotEmpty) ...[
            const SizedBox(height: 1),
            Text(
              tithiHindi,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 7,
                color: cs.onSurface.withValues(alpha: 0.5),
                height: 1.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          // Festival dot
          if (hasFestival) ...[
            const SizedBox(height: 2),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: AppTheme.saffron,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

