import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/mock_data_repository.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/entities/rashi_entity.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../../../calendar/presentation/pages/hindu_calendar_page.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../bloc/home_bloc.dart';
import '../../../panchang/presentation/bloc/panchang_bloc.dart';
import '../../../rashifal/presentation/bloc/rashifal_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final settings = state is SettingsLoaded
            ? state.settings
            : const AppSettings();
        final userRashiId = settings.rashiId ?? 'singh';

        return Scaffold(
          drawer: const AppDrawer(),
          body: IndexedStack(
            index: _selectedNavIndex,
            children: [
              _HomeTab(userRashiId: userRashiId),
              _AllRashiTab(isHindi: settings.isHindi),
              _PanchangTab(isHindi: settings.isHindi),
              _CalendarTab(isHindi: settings.isHindi),
            ],
          ),
          bottomNavigationBar: _BottomNav(
            currentIndex: _selectedNavIndex,
            onTap: (i) => setState(() => _selectedNavIndex = i),
          ),
        );
      },
    );
  }
}

// ==================== HOME TAB ====================
class _HomeTab extends StatelessWidget {
  final String userRashiId;
  const _HomeTab({required this.userRashiId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeBloc>(
      create: (_) => getIt<HomeBloc>()..add(HomeLoadEvent(userRashiId)),
      child: _HomeTabContent(userRashiId: userRashiId),
    );
  }
}

class _HomeTabContent extends StatelessWidget {
  final String userRashiId;
  const _HomeTabContent({required this.userRashiId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final rashiColor = AppTheme.rashiColors[userRashiId] ?? AppTheme.saffron;

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        // ── Loading ──────────────────────────────────────────────────────────
        if (state is HomeLoading || state is HomeInitial) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.saffron),
          );
        }

        // ── Error ────────────────────────────────────────────────────────────
        if (state is HomeError) {
          return _HomeErrorView(
            message: state.message,
            isNetworkError: state.isNetworkError,
            onRetry: () => context.read<HomeBloc>().add(const HomeForceRefreshEvent()),
          );
        }

        // ── Loaded ───────────────────────────────────────────────────────────
        if (state is HomeLoaded) {
          return RefreshIndicator(
            color: AppTheme.saffron,
            onRefresh: () async {
              final bloc = context.read<HomeBloc>();
              bloc.add(const HomeForceRefreshEvent());
              // Wait for the bloc to emit a non-loading state
              await bloc.stream.firstWhere((s) => s is! HomeLoading);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Offline banner — only shown when serving stale cache
                if (state.isOffline)
                  const SliverToBoxAdapter(child: _OfflineBanner()),

                // Sample data banner — shown when backend DB is not seeded yet
                if (state.isUsingMockData)
                  const SliverToBoxAdapter(child: _MockDataBanner()),

                // Header
                SliverToBoxAdapter(
                  child: _HomeHeader(rashi: state.myRashi, color: rashiColor),
                ),

                // Today card - hero
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _HeroRashifalCard(
                      rashifal: state.myRashifal,
                      rashi: state.myRashi,
                      color: rashiColor,
                    ),
                  ),
                ),

                // Lucky info
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: _LuckyInfoRow(rashifal: state.myRashifal),
                  ),
                ),

                // Today's panchang mini
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _PanchangMiniCard(panchang: state.panchang),
                  ),
                ),

                // Tips
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: _TipsCard(rashifal: state.myRashifal),
                  ),
                ),

                // Upcoming festivals
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l.upcomingFestivals,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context)
                              .pushNamed(AppRouter.hinduCalendar),
                          child: Text(
                            l.viewAll,
                            style: const TextStyle(color: AppTheme.saffron),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 140,
                    child: state.upcomingHolidays.isEmpty
                        ? Center(
                            child: Text(
                              l.upcomingFestivals,
                              style: TextStyle(
                                fontSize: 13,
                                color: cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            scrollDirection: Axis.horizontal,
                            itemCount: state.upcomingHolidays.take(5).length,
                            itemBuilder: (_, i) =>
                                _FestivalChip(holiday: state.upcomingHolidays[i]),
                          ),
                  ),
                ),

                // All rashis quick scroll
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.allRashis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _AllRashiScroll(
                          rashifal: state.allRashifal,
                          userRashiId: userRashiId,
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

/// Subtle banner when we're showing stale cache data (device is offline).
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.orange.shade100,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off_rounded, size: 16, color: Colors.orange.shade900),
          const SizedBox(width: 8),
          Text(
            'ऑफलाइन मोड — पुराना डेटा दिखा रहे हैं',
            style: TextStyle(
              fontSize: 12,
              color: Colors.orange.shade900,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner shown when the backend DB has no panchang data seeded yet.
/// The app is showing mock/sample data as a fallback.
class _MockDataBanner extends StatelessWidget {
  const _MockDataBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.blue.shade50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.science_outlined, size: 16, color: Colors.blue.shade800),
          const SizedBox(width: 8),
          Text(
            'सैंपल डेटा — बैकएंड में डेटा उपलब्ध नहीं है',
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue.shade800,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen error view shown when no data could be loaded at all.
class _HomeErrorView extends StatelessWidget {
  final String message;
  final bool isNetworkError;
  final VoidCallback onRetry;

  const _HomeErrorView({
    required this.message,
    required this.isNetworkError,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isNetworkError ? Icons.cloud_off_rounded : Icons.error_outline,
              size: 72,
              color: AppTheme.saffron.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 16),
            Text(
              isNetworkError
                  ? 'इंटरनेट कनेक्शन नहीं है'
                  : 'डेटा लोड नहीं हो सका',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('पुनः प्रयास करें'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.saffron,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== HOME HEADER ====================
class _HomeHeader extends StatefulWidget {
  final RashiEntity rashi;
  final Color color;

  const _HomeHeader({required this.rashi, required this.color});

  @override
  State<_HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<_HomeHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowCtrl;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.3, end: 0.8).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rashi = widget.rashi;
    final color = widget.color;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    String getTodayDate() {
      final now = DateTime.now();
      if (l.isHindi) {
        final months = ['जन', 'फर', 'मार्च', 'अप्रै', 'मई', 'जून', 'जुल', 'अग', 'सित', 'अक्तू', 'नव', 'दिस'];
        final days = ['सोम', 'मंगल', 'बुध', 'गुरु', 'शुक्र', 'शनि', 'रवि'];
        return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
      } else {
        final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
      }
    }

    final userName = context.select<SettingsBloc, String?>((bloc) {
      final st = bloc.state;
      return st is SettingsLoaded ? st.settings.userName : null;
    });

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 20, right: 20, bottom: 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ),
      ),
      child: Column(
        children: [
          // Top row: menu + date
          Row(
            children: [
              GestureDetector(
                onTap: () => Scaffold.of(context).openDrawer(),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Icon(Icons.menu_rounded, size: 20, color: cs.onSurface),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  getTodayDate(),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              // Rashi symbol with subtle glow
              AnimatedBuilder(
                animation: _glowAnim,
                builder: (_, child) => Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.12),
                    border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: _glowAnim.value * 0.3),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(rashi.symbol, style: const TextStyle(fontSize: 22)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Greeting
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${l.namaste} ',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                          fontFamily: l.isHindi ? 'NotoSansDevanagari' : 'Poppins',
                        ),
                      ),
                      if (userName != null && userName.isNotEmpty)
                        TextSpan(
                          text: userName,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        )
                      else
                        TextSpan(
                          text: l.isHindi ? rashi.nameHindi : rashi.nameEnglish,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: color,
                            fontFamily: l.isHindi ? 'NotoSansDevanagari' : 'Poppins',
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l.dailyForecast,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== HERO CARD ====================
class _HeroRashifalCard extends StatelessWidget {
  final RashifalEntity rashifal;
  final RashiEntity rashi;
  final Color color;

  const _HeroRashifalCard({
    required this.rashifal,
    required this.rashi,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.2),
            cs.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20, top: -20,
            child: Text(
              rashi.symbol,
              style: TextStyle(fontSize: 120, color: color.withValues(alpha: 0.06)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Text(rashi.symbol, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(
                            l.isHindi
                                ? '${rashi.nameHindi} ${l.rashifalLabel}'
                                : '${rashi.nameEnglish} ${l.rashifalLabel}',
                            style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    _OverallScore(score: rashifal.scores.overall, color: color),
                  ],
                ),
                const SizedBox(height: 16),
                // Title
                Text(
                  l.isHindi ? rashifal.titleHindi : rashifal.titleEnglish,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                // Prediction
                Text(
                  l.isHindi ? rashifal.predictionHindi : rashifal.predictionEnglish,
                  style: TextStyle(
                    fontSize: 14,
                    color: cs.onSurface.withValues(alpha: 0.8),
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 16),
                // Read more
                GestureDetector(
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRouter.rashifalDetail,
                    arguments: {'rashiId': rashi.id},
                  ),
                  child: Row(
                    children: [
                      Text(
                        l.readMore,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward, size: 16, color: color),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverallScore extends StatelessWidget {
  final int score;
  final Color color;
  const _OverallScore({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48, height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$score', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
          Text('%', style: TextStyle(fontSize: 9, color: color.withValues(alpha: 0.7))),
        ],
      ),
    );
  }
}

// ==================== LUCKY INFO ====================
class _LuckyInfoRow extends StatelessWidget {
  final RashifalEntity rashifal;
  const _LuckyInfoRow({required this.rashifal});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final compatRashi = MockDataRepository.allRashis
        .firstWhere((r) => r.id == rashifal.compatibleRashi);

    return Row(
      children: [
        Expanded(child: _LuckyChip(icon: '🔢', label: l.luckyNumber, value: '${rashifal.luckyNumber}')),
        const SizedBox(width: 10),
        Expanded(child: _LuckyChip(
          icon: '🎨',
          label: l.luckyColor,
          value: l.isHindi ? rashifal.luckyColorHindi : rashifal.luckyColor,
        )),
        const SizedBox(width: 10),
        Expanded(child: _LuckyChip(
          icon: '⭐',
          label: l.compatibleRashi,
          value: l.isHindi ? compatRashi.nameHindi : compatRashi.nameEnglish,
        )),
      ],
    );
  }
}

class _LuckyChip extends StatelessWidget {
  final String icon, label, value;
  const _LuckyChip({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 6),
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.gold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ==================== PANCHANG MINI ====================
class _PanchangMiniCard extends StatelessWidget {
  final PanchangEntity panchang;
  const _PanchangMiniCard({required this.panchang});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(AppRouter.panchang),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.gold.withValues(alpha: 0.1), cs.surface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.gold.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l.todayPanchang,
                  style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700,
                    color: AppTheme.gold,
                  ),
                ),
                Row(children: [
                  Text(l.viewFull, style: theme.textTheme.bodySmall),
                  Icon(Icons.chevron_right, size: 16, color: cs.onSurface.withValues(alpha: 0.5)),
                ]),
              ],
            ),
            const SizedBox(height: 16),
            Row(children: [
              _PanchangItem(l.tithi, l.isHindi ? panchang.tithiHindi : panchang.tithi),
              _PanchangItem(l.nakshatra, l.isHindi ? panchang.nakshatraHindi : panchang.nakshatra),
              _PanchangItem(l.yoga, l.isHindi ? panchang.yogaHindi : panchang.yoga),
              _PanchangItem(l.paksha, l.isHindi ? panchang.pakshaHindi : panchang.paksha),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.wb_sunny_outlined, size: 14, color: AppTheme.gold),
              const SizedBox(width: 4),
              Text('${l.sunrise}: ${panchang.sunriseTime}', style: theme.textTheme.bodySmall),
              const SizedBox(width: 16),
              Icon(Icons.nightlight_outlined, size: 14, color: cs.onSurface.withValues(alpha: 0.4)),
              const SizedBox(width: 4),
              Text('${l.sunset}: ${panchang.sunsetTime}', style: theme.textTheme.bodySmall),
            ]),
          ],
        ),
      ),
    );
  }
}

class _PanchangItem extends StatelessWidget {
  final String label, value;
  const _PanchangItem(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
      ]),
    );
  }
}

// ==================== TIPS CARD ====================
class _TipsCard extends StatelessWidget {
  final RashifalEntity rashifal;
  const _TipsCard({required this.rashifal});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final tips = l.isHindi ? rashifal.tipsHindi : rashifal.tipsEnglish;
    final remedy = l.isHindi ? rashifal.remedyHindi : rashifal.remedyEnglish;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.tipsAndRemedies,
            style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          ...tips.asMap().entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24, height: 24,
                    decoration: BoxDecoration(
                      color: AppTheme.saffron.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${e.key + 1}',
                        style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700,
                          color: AppTheme.saffron,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      e.value,
                      style: TextStyle(
                        fontSize: 14,
                        color: cs.onSurface.withValues(alpha: 0.85),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(color: theme.dividerColor),
          const SizedBox(height: 8),
          Text(
            l.todayRemedy,
            style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w600,
              color: AppTheme.gold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            remedy,
            style: TextStyle(
              fontSize: 14,
              color: cs.onSurface.withValues(alpha: 0.85),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== FESTIVAL CHIP ====================
class _FestivalChip extends StatelessWidget {
  final HinduHolidayEntity holiday;
  const _FestivalChip({required this.holiday});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final diff = holiday.date.difference(DateTime.now()).inDays;

    String daysLeftText() {
      if (diff == 0) return l.today;
      if (diff == 1) return l.tomorrow;
      return l.daysLeft(diff);
    }

    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          splashColor: AppTheme.saffron.withValues(alpha: 0.1),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.dividerColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(holiday.emoji, style: const TextStyle(fontSize: 28)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.isHindi ? holiday.nameHindi : holiday.nameEnglish,
                      style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.saffron.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        daysLeftText(),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.saffron,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== ALL RASHI SCROLL ====================
class _AllRashiScroll extends StatelessWidget {
  final Map<String, RashifalEntity> rashifal;
  final String userRashiId;
  const _AllRashiScroll({required this.rashifal, required this.userRashiId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: MockDataRepository.allRashis.length,
        itemBuilder: (_, i) {
          final rashi = MockDataRepository.allRashis[i];
          final rf = rashifal[rashi.id];
          final color = AppTheme.rashiColors[rashi.id] ?? AppTheme.saffron;
          final isUser = rashi.id == userRashiId;

          return GestureDetector(
            onTap: () => Navigator.of(context).pushNamed(
              AppRouter.rashifalDetail,
              arguments: {'rashiId': rashi.id},
            ),
            child: Container(
              width: 80,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: isUser ? color.withValues(alpha: 0.15) : cs.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isUser ? color : theme.dividerColor,
                  width: isUser ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(rashi.symbol, style: TextStyle(fontSize: 24, color: color)),
                  const SizedBox(height: 4),
                  Text(
                    l.isHindi ? rashi.nameHindi : rashi.nameEnglish,
                    style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  if (rf != null)
                    Text('${rf.scores.overall}%', style: TextStyle(fontSize: 10, color: color)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==================== ALL RASHI TAB ====================
class _AllRashiTab extends StatelessWidget {
  final bool isHindi;
  const _AllRashiTab({required this.isHindi});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    // Provide a local RashifalBloc so this tab can load today's rashifal map
    return BlocProvider<RashifalBloc>(
      create: (_) => getIt<RashifalBloc>()..add(const RashifalLoadAllEvent()),
      child: BlocBuilder<RashifalBloc, RashifalState>(
        builder: (context, state) {
          if (state is RashifalLoading || state is RashifalInitial) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  automaticallyImplyLeading: false,
                  backgroundColor: theme.scaffoldBackgroundColor,
                  leading: IconButton(
                    icon: Icon(Icons.menu_rounded, color: cs.onSurface, size: 22),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                  title: Text(l.allRashisToday, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20, color: cs.onSurface)),
                ),
                SliverToBoxAdapter(child: Center(child: CircularProgressIndicator(color: AppTheme.saffron))),
              ],
            );
          }

          if (state is RashifalError) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  automaticallyImplyLeading: false,
                  backgroundColor: theme.scaffoldBackgroundColor,
                  leading: IconButton(
                    icon: Icon(Icons.menu_rounded, color: cs.onSurface, size: 22),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                  title: Text(l.allRashisToday, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20, color: cs.onSurface)),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(children: [Text('Error: ${state.message}'), const SizedBox(height: 12), ElevatedButton(onPressed: () => context.read<RashifalBloc>().add(const RashifalLoadAllEvent()), child: const Text('Retry'))]),
                  ),
                ),
              ],
            );
          }

          final rashifalMap = (state as RashifalAllLoaded).rashifals;
          final rashiList = (state as RashifalAllLoaded).rashiList;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                automaticallyImplyLeading: false,
                backgroundColor: theme.scaffoldBackgroundColor,
                leading: IconButton(
                  icon: Icon(Icons.menu_rounded, color: cs.onSurface, size: 22),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
                title: Text(
                  l.allRashisToday,
                  style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 20,
                    color: cs.onSurface,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final rashi = rashiList[i];
                      final rf = rashifalMap[rashi.id]!;
                      final color = AppTheme.rashiColors[rashi.id] ?? AppTheme.saffron;

                      return GestureDetector(
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRouter.rashifalDetail,
                          arguments: {'rashiId': rashi.id},
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [color.withValues(alpha: 0.12), cs.surface],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: color.withValues(alpha: 0.25)),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(rashi.symbol, style: TextStyle(fontSize: 32, color: color)),
                                  _CircularScore(score: rf.scores.overall, color: color),
                                ],
                              ),
                              const Spacer(),
                              Text(
                                isHindi ? rashi.nameHindi : rashi.nameEnglish,
                                style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isHindi ? rf.titleHindi : rf.titleEnglish,
                                style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: rashiList.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.9,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CircularScore extends StatelessWidget {
  final int score;
  final Color color;
  const _CircularScore({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40, height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: score / 100,
            strokeWidth: 3,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation(color),
          ),
          Text('$score', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

// ==================== PANCHANG TAB ====================
class _PanchangTab extends StatelessWidget {
  final bool isHindi;
  const _PanchangTab({required this.isHindi});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    // Provide a local PanchangBloc for the tab so it can load panchang data
    return BlocProvider<PanchangBloc>(
      create: (_) => getIt<PanchangBloc>()..add(const PanchangLoadEvent()),
      child: BlocBuilder<PanchangBloc, PanchangState>(
        builder: (context, state) {
          if (state is PanchangLoading || state is PanchangInitial) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  automaticallyImplyLeading: false,
                  backgroundColor: theme.scaffoldBackgroundColor,
                  leading: IconButton(
                    icon: Icon(Icons.menu_rounded, color: cs.onSurface, size: 22),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                  title: Text(
                    l.panchang,
                    style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 22,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator(color: AppTheme.gold)),
                ),
              ],
            );
          }

          if (state is PanchangError) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  automaticallyImplyLeading: false,
                  backgroundColor: theme.scaffoldBackgroundColor,
                  leading: IconButton(
                    icon: Icon(Icons.menu_rounded, color: cs.onSurface, size: 22),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                  title: Text(l.panchang, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22, color: cs.onSurface)),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(children: [Text('Error: ${state.message}'), const SizedBox(height: 12), ElevatedButton(onPressed: () => context.read<PanchangBloc>().add(const PanchangLoadEvent()), child: const Text('Retry'))]),
                  ),
                ),
              ],
            );
          }

          final p = (state as PanchangLoaded).panchang;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                automaticallyImplyLeading: false,
                backgroundColor: theme.scaffoldBackgroundColor,
                leading: IconButton(
                  icon: Icon(Icons.menu_rounded, color: cs.onSurface, size: 22),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
                title: Text(
                  l.panchang,
                  style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 22,
                    color: cs.onSurface,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Date header
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.gold.withValues(alpha: 0.15), cs.surface],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.gold.withValues(alpha: 0.25)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.gold.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Text('📅', style: TextStyle(fontSize: 28)),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${isHindi ? p.monthHindi : p.month} ${l.maas}',
                                  style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w700,
                                    color: AppTheme.gold,
                                  ),
                                ),
                                Text(
                                  '${isHindi ? p.varaHindi : p.vara} • ${isHindi ? p.pakshaHindi : p.paksha}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Grid
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        childAspectRatio: 2.0,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        children: [
                          _PanchangDetailCard(l.tithi, isHindi ? p.tithiHindi : p.tithi, '🌙'),
                          _PanchangDetailCard(l.nakshatra, isHindi ? p.nakshatraHindi : p.nakshatra, '⭐'),
                          _PanchangDetailCard(l.yoga, isHindi ? p.yogaHindi : p.yoga, '🔯'),
                          _PanchangDetailCard(l.karana, isHindi ? p.karanaHindi : p.karana, '☀️'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Sunrise/Sunset
                      Row(children: [
                        Expanded(child: _TimeCard(l.sunrise, p.sunriseTime, '🌅', AppTheme.gold)),
                        const SizedBox(width: 12),
                        Expanded(child: _TimeCard(l.sunset, p.sunsetTime, '🌇', AppTheme.saffron)),
                      ]),
                      const SizedBox(height: 16),
                      // Muhurta
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: theme.dividerColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.muhurta,
                              style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _MuhurtRow(l.auspicious, p.auspiciousTime, AppTheme.successGreen),
                            _MuhurtRow(l.rahuKaal, p.rahuKaalam, AppTheme.errorRed),
                            _MuhurtRow(l.gulikaKaal, p.gulikaKaalam, AppTheme.gold),
                            _MuhurtRow(l.yamagandam, p.yamagandam, AppTheme.saffron),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PanchangDetailCard extends StatelessWidget {
  final String label, value, emoji;
  const _PanchangDetailCard(this.label, this.value, this.emoji);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface)),
            ],
          ),
        ),
      ]),
    );
  }
}

class _TimeCard extends StatelessWidget {
  final String label, time, emoji;
  final Color color;
  const _TimeCard(this.label, this.time, this.emoji, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(time, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        ]),
      ]),
    );
  }
}

class _MuhurtRow extends StatelessWidget {
  final String label, time;
  final Color color;
  const _MuhurtRow(this.label, this.time, this.color);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurface)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(time, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ),
        ],
      ),
    );
  }
}

// ==================== CALENDAR TAB ====================
class _CalendarTab extends StatelessWidget {
  final bool isHindi;
  const _CalendarTab({required this.isHindi});

  @override
  Widget build(BuildContext context) {
    return const HinduCalendarPage(isEmbedded: true);
  }
}

// ==================== BOTTOM NAV ====================
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    final items = [
      _NavItem(Icons.home_rounded, l.home),
      _NavItem(Icons.auto_awesome, l.rashifal),
      _NavItem(Icons.calendar_month_rounded, l.panchang),
      _NavItem(Icons.festival_rounded, l.calendar),
    ];

    return Container(
      height: 72 + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
        child: Row(
          children: items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            final isSelected = currentIndex == i;

            return Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onTap(i),
                  splashColor: AppTheme.saffron.withValues(alpha: 0.08),
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.saffron.withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: AnimatedScale(
                          scale: isSelected ? 1.1 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            item.icon,
                            size: 22,
                            color: isSelected ? AppTheme.saffron : cs.onSurface.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: isSelected ? 11 : 10,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                          color: isSelected ? AppTheme.saffron : cs.onSurface.withValues(alpha: 0.4),
                          fontFamily: 'Poppins',
                        ),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}
