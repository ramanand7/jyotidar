import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/panchang_bloc.dart';

final getIt = GetIt.instance;

class PanchangPage extends StatefulWidget {
  const PanchangPage({super.key});

  @override
  State<PanchangPage> createState() => _PanchangPageState();
}

class _PanchangPageState extends State<PanchangPage> {
  @override
  void initState() {
    super.initState();
    // Load panchang data when page is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PanchangBloc>().add(const PanchangLoadEvent());
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.panchang, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: cs.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocBuilder<PanchangBloc, PanchangState>(
        builder: (context, state) {
          if (state is PanchangLoading) {
            return Center(
              child: CircularProgressIndicator(color: AppTheme.gold),
            );
          }

          if (state is PanchangError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 16),
                   ElevatedButton(
                    onPressed: () => context.read<PanchangBloc>().add(const PanchangLoadEvent()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is PanchangLoaded) {
            final p = state.panchang;
            return _buildPanchangContent(context, p, theme, cs, l);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildPanchangContent(
    BuildContext context,
    dynamic p,
    ThemeData theme,
    ColorScheme cs,
    AppLocalizations l,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Date Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppTheme.gold.withValues(alpha: 0.15), cs.surface]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.gold.withValues(alpha: 0.25)),
            ),
            child: Row(children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.gold.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Center(child: Text('📅', style: TextStyle(fontSize: 26))),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l.isHindi ? p.monthHindi : p.month} ${l.maas}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.gold)),
                  Text('${l.isHindi ? p.varaHindi : p.vara} • ${l.isHindi ? p.pakshaHindi : p.paksha}',
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ]),
          ),
          const SizedBox(height: 14),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 2.2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              _DetailCard('🌙', l.tithi, l.isHindi ? p.tithiHindi : p.tithi),
              _DetailCard('⭐', l.nakshatra, l.isHindi ? p.nakshatraHindi : p.nakshatra),
              _DetailCard('🔯', l.yoga, l.isHindi ? p.yogaHindi : p.yoga),
              _DetailCard('☀️', l.karana, l.isHindi ? p.karanaHindi : p.karana),
            ],
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _TimeCard('🌅', l.sunrise, p.sunriseTime, AppTheme.gold)),
            const SizedBox(width: 12),
            Expanded(child: _TimeCard('🌇', l.sunset, p.sunsetTime, AppTheme.saffron)),
          ]),
          const SizedBox(height: 14),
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
                Text(l.muhurta, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
                const SizedBox(height: 14),
                _MuhurtRow(l.auspicious, p.auspiciousTime, AppTheme.successGreen),
                _MuhurtRow(l.rahuKaal, p.rahuKaalam, AppTheme.errorRed),
                _MuhurtRow(l.gulikaKaal, p.gulikaKaalam, AppTheme.gold),
                _MuhurtRow(l.yamagandam, p.yamagandam, AppTheme.saffron),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String emoji, label, value;
  const _DetailCard(this.emoji, this.label, this.value);
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: theme.dividerColor)),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(label, style: theme.textTheme.bodySmall),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
        ])),
      ]),
    );
  }
}

class _TimeCard extends StatelessWidget {
  final String emoji, label, time;
  final Color color;
  const _TimeCard(this.emoji, this.label, this.time, this.color);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(time, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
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
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
            child: Text(time, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ),
        ],
      ),
    );
  }
}
