import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _ctrl = PageController();
  int _page = 0;

  static const _items = [
    _OBItem('🔮', 'अपनी राशि जानें', 'Know Your Rashi',
      'वैदिक ज्योतिष के आधार पर अपनी राशि जानें और दैनिक भविष्यवाणी पाएं',
      'Know your Rashi based on Vedic astrology and get daily predictions'),
    _OBItem('📅', 'हिंदू पंचांग', 'Hindu Panchang',
      'तिथि, नक्षत्र, योग, करण और राहुकाल — सब कुछ एक जगह',
      'Tithi, Nakshatra, Yoga, Karana and Rahukaal — everything in one place'),
    _OBItem('🪔', 'त्योहार और व्रत', 'Festivals & Vrats',
      'सभी हिंदू त्योहारों और व्रतों की जानकारी एक क्लिक पर',
      'Information about all Hindu festivals and vrats at one click'),
  ];

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final settings = state is SettingsLoaded ? state.settings : const AppSettings();
        final isHindi = settings.isHindi;

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // Language toggle
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _LangChip('हिंदी', isHindi, () {
                        context.read<SettingsBloc>().add(const SettingsChangeLanguageEvent('hi'));
                      }),
                      const SizedBox(width: 8),
                      _LangChip('English', !isHindi, () {
                        context.read<SettingsBloc>().add(const SettingsChangeLanguageEvent('en'));
                      }),
                    ],
                  ),
                ),
                // Pages
                Expanded(
                  child: PageView.builder(
                    controller: _ctrl,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemCount: _items.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 140, height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(colors: [AppTheme.saffron.withValues(alpha: 0.15), Colors.transparent]),
                              border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.25)),
                            ),
                            child: Center(child: Text(_items[i].emoji, style: const TextStyle(fontSize: 64))),
                          ),
                          const SizedBox(height: 40),
                          Text(
                            isHindi ? _items[i].titleHi : _items[i].titleEn,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: cs.onSurface, height: 1.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isHindi ? _items[i].subHi : _items[i].subEn,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, color: cs.onSurface.withValues(alpha: 0.6), height: 1.6),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Dots + button
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_items.length, (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _page == i ? 24 : 8, height: 8,
                          decoration: BoxDecoration(
                            color: _page == i ? AppTheme.saffron : cs.onSurface.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        )),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity, height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_page < _items.length - 1) {
                              _ctrl.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
                            } else {
                              Navigator.of(context).pushReplacementNamed(AppRouter.rashiSetup);
                            }
                          },
                          child: Text(
                            _page < _items.length - 1
                                ? (isHindi ? 'आगे बढ़ें' : 'Next')
                                : (isHindi ? 'शुरू करें' : 'Get Started'),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      if (_page < _items.length - 1)
                        TextButton(
                          onPressed: () => Navigator.of(context).pushReplacementNamed(AppRouter.rashiSetup),
                          child: Text(
                            isHindi ? 'छोड़ें' : 'Skip',
                            style: TextStyle(color: cs.onSurface.withValues(alpha: 0.4)),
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

class _LangChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LangChip(this.label, this.selected, this.onTap);
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.saffron : cs.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.saffron : Theme.of(context).dividerColor),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : cs.onSurface.withValues(alpha: 0.5), fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _OBItem {
  final String emoji, titleHi, titleEn, subHi, subEn;
  const _OBItem(this.emoji, this.titleHi, this.titleEn, this.subHi, this.subEn);
}
