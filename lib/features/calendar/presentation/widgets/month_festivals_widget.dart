import 'package:flutter/material.dart';
import '../../../../core/entities/rashi_entity.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';

class MonthFestivalsWidget extends StatelessWidget {
  final List<HinduHolidayEntity> festivals;
  final String monthTitle;

  const MonthFestivalsWidget({
    super.key,
    required this.festivals,
    required this.monthTitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (festivals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Center(
            child: Text(
              l.isHindi ? 'इस माह कोई त्योहार नहीं' : 'No festivals this month',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.saffron,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l.isHindi ? '🎪 $monthTitle के त्योहार' : '🎪 $monthTitle Festivals',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.saffron.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${festivals.length}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.saffron,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Horizontal scrollable festival chips
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: festivals.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final f = festivals[i];
                return _FestivalChip(festival: f, l: l, cs: cs, isDark: isDark);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FestivalChip extends StatelessWidget {
  final HinduHolidayEntity festival;
  final AppLocalizations l;
  final ColorScheme cs;
  final bool isDark;

  const _FestivalChip({
    required this.festival,
    required this.l,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final monthNames = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

    return Container(
      width: 120,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardBg : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(festival.emoji, style: const TextStyle(fontSize: 20)),
              const Spacer(),
              Text(
                '${festival.date.day} ${monthNames[festival.date.month - 1]}',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.saffron,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            l.isHindi ? festival.nameHindi : festival.nameEnglish,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
              height: 1.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: _typeColor(festival.type).withValues(alpha: 0.12),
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
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'Festival': return AppTheme.saffron;
      case 'Vrat': return Colors.green;
      case 'Ekadashi': return Colors.purple;
      case 'National': return Colors.blue;
      default: return AppTheme.saffron;
    }
  }
}

class UpcomingFestivalsWidget extends StatelessWidget {
  final List<HinduHolidayEntity> festivals;

  const UpcomingFestivalsWidget({super.key, required this.festivals});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    if (festivals.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.gold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l.upcomingFestivals,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Festival list
          ...festivals.map((f) {
            final now = DateTime.now();
            final daysLeft = f.date.difference(DateTime(now.year, now.month, now.day)).inDays;
            final isPast = daysLeft < 0;
            final isToday = daysLeft == 0;
            final monthNames = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
            final dateStr = '${f.date.day} ${monthNames[f.date.month - 1]} ${f.date.year}';

            String daysText() {
              if (isToday) return l.today;
              if (daysLeft == 1) return l.tomorrow;
              return l.daysShort(daysLeft);
            }

            return Opacity(
              opacity: isPast ? 0.5 : 1.0,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppTheme.saffron.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(f.emoji, style: const TextStyle(fontSize: 20)),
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
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l.isHindi ? f.descriptionHindi : f.descriptionEnglish,
                            style: theme.textTheme.bodySmall?.copyWith(height: 1.3),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(dateStr, style: TextStyle(fontSize: 10, color: cs.onSurface.withValues(alpha: 0.5))),
                        if (!isPast) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: isToday
                                  ? AppTheme.saffron.withValues(alpha: 0.15)
                                  : daysLeft <= 7
                                      ? AppTheme.gold.withValues(alpha: 0.12)
                                      : cs.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: theme.dividerColor),
                            ),
                            child: Text(
                              daysText(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isToday
                                    ? AppTheme.saffron
                                    : daysLeft <= 7
                                        ? AppTheme.gold
                                        : cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

