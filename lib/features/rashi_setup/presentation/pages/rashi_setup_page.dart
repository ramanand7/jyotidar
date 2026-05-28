import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/data/mock_data_repository.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';

class RashiSetupPage extends StatefulWidget {
  const RashiSetupPage({super.key});

  @override
  State<RashiSetupPage> createState() => _RashiSetupPageState();
}

class _RashiSetupPageState extends State<RashiSetupPage>
    with SingleTickerProviderStateMixin {
  bool? _knowsRashi;
  String? _selectedRashiId;
  final TextEditingController _nameCtrl = TextEditingController();
  DateTime? _dob;
  TimeOfDay? _tob;
  String? _placeOfBirth;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _proceed() async {
    final bloc = context.read<SettingsBloc>();
    final prefs = getIt<SharedPreferences>();

    // Save rashi first
    if (_selectedRashiId != null) {
      bloc.add(SettingsSetRashiEvent(_selectedRashiId!));
      await prefs.setString('user_rashi_id', _selectedRashiId!);
    }
    // Save name
    if (_nameCtrl.text.trim().isNotEmpty) {
      bloc.add(SettingsSetUserNameEvent(_nameCtrl.text.trim()));
      await prefs.setString('user_name', _nameCtrl.text.trim());
    }
    // Mark onboarding done only after rashi is saved
    await prefs.setBool('onboarding_done', true);
    // Navigate to home
    if (mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      const Text('🌟', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 16),
                      Text(
                        l.chooseRashi,
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                          height: 1.2,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Name
                      Text(l.yourName, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameCtrl,
                        style: TextStyle(color: cs.onSurface),
                        decoration: InputDecoration(
                          hintText: l.enterName,
                          prefixIcon: const Icon(Icons.person_outline, color: AppTheme.saffron),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Know rashi toggle
                      Text(l.knowRashiQ, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _ToggleCard(
                              label: l.yesKnow,
                              emoji: '✅',
                              isSelected: _knowsRashi == true,
                              onTap: () => setState(() => _knowsRashi = true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ToggleCard(
                              label: l.noKnow,
                              emoji: '🤔',
                              isSelected: _knowsRashi == false,
                              onTap: () => setState(() => _knowsRashi = false),
                            ),
                          ),
                        ],
                      ),

                      if (_knowsRashi == true) ...[
                        const SizedBox(height: 32),
                        Text(l.selectRashi, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                        const SizedBox(height: 16),
                        _RashiGrid(
                          selectedId: _selectedRashiId,
                          onSelect: (id) => setState(() => _selectedRashiId = id),
                        ),
                      ],

                      if (_knowsRashi == false) ...[
                        const SizedBox(height: 32),
                        Text(l.birthDetails, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                        const SizedBox(height: 4),
                        Text(l.calcRashi, style: theme.textTheme.bodySmall),
                        const SizedBox(height: 16),

                        _InfoTile(
                          icon: Icons.calendar_today_outlined,
                          label: l.dob,
                          value: _dob != null
                              ? '${_dob!.day}/${_dob!.month}/${_dob!.year}'
                              : null,
                          placeholder: l.selectLabel,
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime(1990),
                              firstDate: DateTime(1920),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) {
                              setState(() {
                                _dob = date;
                                _selectedRashiId =
                                    RashiCalculator.calculateRashiFromDOB(date);
                              });
                            }
                          },
                        ),

                        const SizedBox(height: 12),

                        _InfoTile(
                          icon: Icons.access_time_outlined,
                          label: l.tob,
                          value: _tob != null ? _tob!.format(context) : null,
                          placeholder: l.optional,
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: const TimeOfDay(hour: 12, minute: 0),
                            );
                            if (time != null) setState(() => _tob = time);
                          },
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          style: TextStyle(color: cs.onSurface),
                          decoration: InputDecoration(
                            hintText: '${l.pob} (${l.optional})',
                            prefixIcon: const Icon(Icons.location_on_outlined, color: AppTheme.saffron),
                          ),
                          onChanged: (v) => _placeOfBirth = v,
                        ),

                        if (_selectedRashiId != null) ...[
                          const SizedBox(height: 24),
                          _CalculatedRashiBanner(rashiId: _selectedRashiId!),
                        ],
                      ],

                      const SizedBox(height: 40),

                      // Proceed button
                      if ((_knowsRashi == true && _selectedRashiId != null) ||
                          (_knowsRashi == false && _dob != null))
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _proceed,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(l.goHome, style: const TextStyle(fontSize: 18)),
                                const SizedBox(width: 12),
                                const Icon(Icons.arrow_forward_ios, size: 16),
                              ],
                            ),
                          ),
                        ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalculatedRashiBanner extends StatelessWidget {
  final String rashiId;
  const _CalculatedRashiBanner({required this.rashiId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final rashi = MockDataRepository.allRashis.firstWhere((r) => r.id == rashiId);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.saffron.withValues(alpha: 0.15), cs.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(rashi.symbol, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.yourRashiIs, style: theme.textTheme.bodySmall),
              Text(
                l.isHindi ? rashi.nameHindi : rashi.nameEnglish,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.saffron,
                ),
              ),
              Text(
                'Swami: ${rashi.lord} • ${rashi.element}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RashiGrid extends StatelessWidget {
  final String? selectedId;
  final Function(String) onSelect;

  const _RashiGrid({required this.selectedId, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.9,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: MockDataRepository.allRashis.length,
      itemBuilder: (_, i) {
        final rashi = MockDataRepository.allRashis[i];
        final isSelected = selectedId == rashi.id;
        final color = AppTheme.rashiColors[rashi.id] ?? AppTheme.saffron;

        return GestureDetector(
          onTap: () => onSelect(rashi.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? color.withValues(alpha: 0.2) : cs.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? color : theme.dividerColor,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(rashi.symbol, style: TextStyle(fontSize: 28, color: color)),
                const SizedBox(height: 6),
                Text(
                  l.isHindi ? rashi.nameHindi : rashi.nameEnglish,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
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

class _ToggleCard extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleCard({
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.saffron.withValues(alpha: 0.12) : cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.saffron : Theme.of(context).dividerColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppTheme.saffron : cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;

  const _InfoTile({
    required this.icon,
    required this.label,
    this.value,
    required this.placeholder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: value != null ? AppTheme.saffron.withValues(alpha: 0.4) : theme.dividerColor,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.saffron, size: 20),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodySmall),
                Text(
                  value ?? placeholder,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: value != null ? cs.onSurface : cs.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: cs.onSurface.withValues(alpha: 0.3), size: 20),
          ],
        ),
      ),
    );
  }
}
