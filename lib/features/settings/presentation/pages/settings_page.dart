import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../presentation/bloc/settings_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.settings, style: const TextStyle(fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: cs.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final settings = state is SettingsLoaded
              ? state.settings
              : const AppSettings();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Language
              _SettingsTile(
                icon: Icons.language_rounded,
                title: l.language,
                subtitle: settings.isHindi ? 'हिंदी' : 'English',
                trailing: Switch.adaptive(
                  value: settings.isHindi,
                  activeColor: AppTheme.saffron,
                  onChanged: (val) {
                    context.read<SettingsBloc>().add(
                      SettingsChangeLanguageEvent(val ? 'hi' : 'en'),
                    );
                  },
                ),
              ),

              // Theme
              _SettingsTile(
                icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                title: l.theme,
                subtitle: isDark ? l.darkMode : l.lightMode,
                trailing: Switch.adaptive(
                  value: isDark,
                  activeColor: AppTheme.saffron,
                  onChanged: (val) {
                    context.read<SettingsBloc>().add(
                      SettingsChangeThemeEvent(val ? 'dark' : 'light'),
                    );
                  },
                ),
              ),

              // Change Rashi
              _SettingsTile(
                icon: Icons.auto_awesome,
                title: l.changeRashi,
                subtitle: settings.rashiId ?? '',
                onTap: () => Navigator.of(context).pushNamed(AppRouter.rashiSetup),
              ),

              // Notifications
              _SettingsTile(
                icon: Icons.notifications_rounded,
                title: l.notifications,
                subtitle: 'Daily 7 AM',
              ),


              // Privacy
              _SettingsTile(
                icon: Icons.lock_outline_rounded,
                title: l.privacy,
                subtitle: '',
              ),

              const SizedBox(height: 24),
              // App info
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.saffron.withValues(alpha: 0.08), cs.surface],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.15)),
                ),
                child: Column(
                  children: [
                    const Text('🕉', style: TextStyle(fontSize: 32)),
                    const SizedBox(height: 8),
                    Text(
                      l.appTitle,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.gold),
                    ),
                    const Text('Version 1.0.0', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(l.appTagline, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.saffron, size: 22),
        title: Text(title, style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600, fontSize: 15)),
        subtitle: subtitle.isNotEmpty
            ? Text(subtitle, style: theme.textTheme.bodySmall)
            : null,
        trailing: trailing ?? Icon(Icons.chevron_right, color: cs.onSurface.withValues(alpha: 0.3)),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
