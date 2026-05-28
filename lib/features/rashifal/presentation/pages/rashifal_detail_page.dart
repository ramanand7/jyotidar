import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/entities/rashi_entity.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/data/mock_data_repository.dart';
import '../bloc/rashifal_bloc.dart';

final getIt = GetIt.instance;

class RashifalDetailPage extends StatefulWidget {
  final String rashiId;

  const RashifalDetailPage({super.key, required this.rashiId});

  @override
  State<RashifalDetailPage> createState() => _RashifalDetailPageState();
}

class _RashifalDetailPageState extends State<RashifalDetailPage> {
  @override
  void initState() {
    super.initState();
    // Load rashifal detail data when page is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RashifalBloc>().add(RashifalLoadDetailEvent(widget.rashiId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    return Scaffold(
      body: BlocBuilder<RashifalBloc, RashifalState>(
        builder: (context, state) {
          if (state is RashifalLoading) {
            return Center(
              child: CircularProgressIndicator(color: AppTheme.gold),
            );
          }

          if (state is RashifalError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 16),
                   ElevatedButton(
                    onPressed: () => context.read<RashifalBloc>().add(RashifalLoadDetailEvent(widget.rashiId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is RashifalDetailLoaded) {
            return _buildDetailPage(context, state.rashifal, state.rashi, theme, cs, l);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildDetailPage(
    BuildContext context,
    RashifalEntity rashifal,
    RashiEntity rashi,
    ThemeData theme,
    ColorScheme cs,
    AppLocalizations l,
  ) {
    final color = AppTheme.rashiColors[rashi.id] ?? AppTheme.saffron;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: cs.onSurface),
            onPressed: () => Navigator.of(context).pop(),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [color.withValues(alpha: 0.25), theme.scaffoldBackgroundColor],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: 0, top: 0,
                    child: Text(
                      rashi.symbol,
                      style: TextStyle(fontSize: 160, color: color.withValues(alpha: 0.06)),
                    ),
                  ),
                  Positioned(
                    bottom: 20, left: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(rashi.symbol, style: TextStyle(fontSize: 40, color: color)),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.isHindi ? rashi.nameHindi : rashi.nameEnglish,
                                  style: TextStyle(
                                    fontSize: 28, fontWeight: FontWeight.w700,
                                    color: cs.onSurface,
                                  ),
                                ),
                                Text(
                                  l.isHindi ? rashi.nameEnglish : rashi.nameHindi,
                                  style: TextStyle(fontSize: 14, color: color),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _InfoBadge(rashi.lord, color),
                            const SizedBox(width: 8),
                            _InfoBadge(rashi.element, color),
                            const SizedBox(width: 8),
                            _InfoBadge(rashi.quality, color),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Today's verdict
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withValues(alpha: 0.15), cs.surface],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.isHindi ? rashifal.titleHindi : rashifal.titleEnglish,
                        style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w700,
                          color: cs.onSurface, height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l.isHindi ? rashifal.predictionHindi : rashifal.predictionEnglish,
                        style: TextStyle(
                          fontSize: 15,
                          color: cs.onSurface.withValues(alpha: 0.85),
                          height: 1.8,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Detailed scores
                Text(l.detailedScores, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
                const SizedBox(height: 16),
                _DetailedScoreCard(scores: rashifal.scores, color: color),

                const SizedBox(height: 20),

                // Lucky info
                Text(l.luckyInfo, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _LuckyDetailCard('🔢', l.luckyNumber, '${rashifal.luckyNumber}', color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _LuckyDetailCard('🎨', l.luckyColor,
                          l.isHindi ? rashifal.luckyColorHindi : rashifal.luckyColor, color),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Row(
                    children: [
                      const Text('⭐', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.compatibleRashi, style: theme.textTheme.bodySmall),
                          Text(
                            () {
                              final cr = MockDataRepository.allRashis
                                  .firstWhere((r) => r.id == rashifal.compatibleRashi);
                              return '${l.isHindi ? cr.nameHindi : cr.nameEnglish} ${cr.symbol}';
                            }(),
                            style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700,
                              color: AppTheme.gold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Tips
                Text(l.todayTips, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
                const SizedBox(height: 16),
                ...(l.isHindi ? rashifal.tipsHindi : rashifal.tipsEnglish).asMap().entries.map(
                  (e) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${e.key + 1}',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            e.value,
                            style: TextStyle(fontSize: 14, color: cs.onSurface.withValues(alpha: 0.85)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Remedy
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.gold.withValues(alpha: 0.12), cs.surface],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.gold.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.todayRemedyFull, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.gold)),
                      const SizedBox(height: 12),
                      Text(
                        l.isHindi ? rashifal.remedyHindi : rashifal.remedyEnglish,
                        style: TextStyle(
                          fontSize: 16,
                          color: cs.onSurface.withValues(alpha: 0.85),
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final String text;
  final Color color;
  const _InfoBadge(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(text, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
    );
  }
}

class _DetailedScoreCard extends StatelessWidget {
  final ScoreEntity scores;
  final Color color;

  const _DetailedScoreCard({required this.scores, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final items = [
      ('❤️', l.health, scores.health),
      ('💕', l.love, scores.love),
      ('💼', l.career, scores.career),
      ('💰', l.finance, scores.finance),
      ('🏠', l.family, scores.family),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Text(item.$1, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                SizedBox(
                  width: 60,
                  child: Text(item.$2, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurface)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: item.$3 / 100,
                      backgroundColor: color.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation(color),
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${item.$3}%', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _LuckyDetailCard extends StatelessWidget {
  final String emoji, label, value;
  final Color color;
  const _LuckyDetailCard(this.emoji, this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodySmall),
                Text(
                  value,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
