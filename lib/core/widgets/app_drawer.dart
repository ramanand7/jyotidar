import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/mock_data_repository.dart';
import '../l10n/app_localizations.dart';
import '../router/app_router.dart';
import '../theme/app_theme.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l = AppLocalizations.of(context);

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final settings = state is SettingsLoaded
            ? state.settings
            : const AppSettings();
        final rashiId = settings.rashiId ?? 'singh';
        final rashi = MockDataRepository.allRashis
            .firstWhere((r) => r.id == rashiId, orElse: () => MockDataRepository.allRashis[4]);
        final rashiColor = AppTheme.rashiColors[rashiId] ?? AppTheme.saffron;
        final userName = settings.userName;

        return Drawer(
          backgroundColor: theme.scaffoldBackgroundColor,
          child: SafeArea(
            child: Column(
              children: [
                // ── Header ──
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        rashiColor.withValues(alpha: 0.2),
                        theme.scaffoldBackgroundColor,
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Om symbol branding
                      Row(
                        children: [
                          Container(
                            width: 56, height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [AppTheme.saffronLight, AppTheme.saffronDark],
                              ),
                              boxShadow: [
                                BoxShadow(color: AppTheme.saffron.withValues(alpha: 0.4), blurRadius: 16),
                              ],
                            ),
                            child: const Center(
                              child: Text('🕉', style: TextStyle(fontSize: 28)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.appTitle,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.gold,
                                  ),
                                ),
                                Text(
                                  l.appTagline,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: cs.onSurface.withValues(alpha: 0.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // User rashi info
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: rashiColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: rashiColor.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            Text(rashi.symbol, style: TextStyle(fontSize: 28, color: rashiColor)),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (userName != null && userName.isNotEmpty)
                                  Text(
                                    userName,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                Text(
                                  l.isHindi ? rashi.nameHindi : rashi.nameEnglish,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: rashiColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Divider(height: 1, color: theme.dividerColor),

                // ── Menu Items ──
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      _DrawerItem(
                        icon: Icons.home_rounded,
                        label: l.home,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.auto_awesome,
                        label: l.rashifal,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, AppRouter.rashifalDetail,
                              arguments: {'rashiId': rashiId});
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.calendar_month_rounded,
                        label: l.panchang,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, AppRouter.panchang);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.festival_rounded,
                        label: l.calendar,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, AppRouter.hinduCalendar);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.settings_rounded,
                        label: l.settings,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, AppRouter.settings);
                        },
                      ),

                      const SizedBox(height: 8),
                      Divider(height: 1, color: theme.dividerColor, indent: 20, endIndent: 20),
                      const SizedBox(height: 8),

                      // ── Language Toggle ──
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        child: Row(
                          children: [
                            Icon(Icons.language_rounded, size: 22, color: cs.onSurface.withValues(alpha: 0.6)),
                            const SizedBox(width: 14),
                            Text(
                              l.language,
                              style: TextStyle(fontSize: 14, color: cs.onSurface.withValues(alpha: 0.7)),
                            ),
                            const Spacer(),
                            _TogglePill(
                              leftLabel: 'हि',
                              rightLabel: 'En',
                              isLeft: settings.isHindi,
                              onTap: () {
                                final newCode = settings.isHindi ? 'en' : 'hi';
                                context.read<SettingsBloc>().add(SettingsChangeLanguageEvent(newCode));
                              },
                            ),
                          ],
                        ),
                      ),

                      // ── Theme Toggle ──
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                              size: 22,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              l.theme,
                              style: TextStyle(fontSize: 14, color: cs.onSurface.withValues(alpha: 0.7)),
                            ),
                            const Spacer(),
                            _TogglePill(
                              leftLabel: '🌙',
                              rightLabel: '☀️',
                              isLeft: isDark,
                              onTap: () {
                                final newTheme = isDark ? 'light' : 'dark';
                                context.read<SettingsBloc>().add(SettingsChangeThemeEvent(newTheme));
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Footer ──
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '🕉 ${l.appTitle}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.gold.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'v1.0.0',
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        leading: Icon(icon, size: 22, color: cs.primary),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: cs.onSurface,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: onTap,
      ),
    );
  }
}

class _TogglePill extends StatelessWidget {
  final String leftLabel;
  final String rightLabel;
  final bool isLeft;
  final VoidCallback onTap;

  const _TogglePill({
    required this.leftLabel,
    required this.rightLabel,
    required this.isLeft,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 34,
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                width: 36,
                height: 34,
                decoration: BoxDecoration(
                  color: AppTheme.saffron,
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Center(
                    child: Text(
                      leftLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isLeft ? Colors.white : cs.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      rightLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: !isLeft ? Colors.white : cs.onSurface.withValues(alpha: 0.5),
                      ),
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
}

