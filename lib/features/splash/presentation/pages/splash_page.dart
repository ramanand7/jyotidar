import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
import '../../../../core/api/daily_sync_service.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _cosmicCtrl, _logoCtrl, _textCtrl;
  late Animation<double> _logoScale, _logoOpacity, _textOpacity;
  late Animation<Offset> _textSlide;

  String _syncStatusText = '';

  @override
  void initState() {
    super.initState();
    _cosmicCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _logoCtrl   = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _textCtrl   = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

    _logoScale   = Tween<double>(begin: 0.3, end: 1.0).animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _logoCtrl, curve: const Interval(0.0, 0.5)));
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeIn));
    _textSlide   = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut));

    _start();
  }

  void _start() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    _textCtrl.forward();

    // ── Single daily API sync (runs in parallel with splash animation) ──
    // If today's data is already cached this completes instantly.
    if (mounted) {
      setState(() => _syncStatusText = 'ग्रह-स्थिति जाँच रहे हैं…');
    }

    final result = await getIt<DailySyncService>().syncTodayIfNeeded();
    if (!mounted) return;

    switch (result) {
      case DailySyncResult.synced:
        setState(() => _syncStatusText = '✨ आज का पंचांग तैयार है');
        break;
      case DailySyncResult.fromCache:
        setState(() => _syncStatusText = '');
        break;
      case DailySyncResult.offlineWithStaleCache:
        // App can still work — show subtle warning, then proceed
        setState(() => _syncStatusText = '⚠️ ऑफलाइन मोड — कल का डेटा दिखा रहे हैं');
        break;
      case DailySyncResult.usingMockFallback:
        // Backend DB not seeded yet — app shows sample data with a banner
        setState(() => _syncStatusText = '📋 सैंपल डेटा दिखा रहे हैं');
        break;
      case DailySyncResult.failed:
        // Cannot proceed — fresh install + no internet. Show retry dialog.
        await _showRetryDialog();
        return; // _showRetryDialog handles re-entry
    }

    // Ensure minimum splash display time
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    _navigateNext();
  }

  Future<void> _showRetryDialog() async {
    if (!mounted) return;
    final shouldRetry = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('इंटरनेट कनेक्शन नहीं है'),
        content: const Text(
          'कृपया अपना इंटरनेट कनेक्शन जाँचें और पुनः प्रयास करें।\n'
          'पहली बार ऐप खोलने के लिए इंटरनेट आवश्यक है।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('बाहर निकलें'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('पुनः प्रयास करें'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (shouldRetry == true) {
      _start(); // re-attempt the whole flow
    } else {
      // Best-effort exit (Android: minimize). On iOS this is a no-op.
      Navigator.of(context).pop();
    }
  }

  void _navigateNext() {
    final prefs = getIt<SharedPreferences>();
    final onboardingDone = prefs.getBool('onboarding_done') ?? false;
    final hasRashi = prefs.getString('user_rashi_id') != null;

    if (onboardingDone && hasRashi) {
      Navigator.of(context).pushReplacementNamed(AppRouter.home);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRouter.onboarding);
    }
  }

  @override
  void dispose() {
    _cosmicCtrl.dispose(); _logoCtrl.dispose(); _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.nightSky,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _cosmicCtrl,
            builder: (_, __) => CustomPaint(
              painter: _CosmicPainter(_cosmicCtrl.value),
              size: MediaQuery.of(context).size,
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _logoCtrl,
                  builder: (_, child) => Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.scale(scale: _logoScale.value, child: child),
                  ),
                  child: Container(
                    width: 120, height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(colors: [AppTheme.saffronLight, AppTheme.saffronDark]),
                      boxShadow: [BoxShadow(color: AppTheme.saffron.withValues(alpha: 0.6), blurRadius: 40, spreadRadius: 10)],
                    ),
                    child: const Center(child: Text('🕉', style: TextStyle(fontSize: 56))),
                  ),
                ),
                const SizedBox(height: 32),
                SlideTransition(
                  position: _textSlide,
                  child: FadeTransition(
                    opacity: _textOpacity,
                    child: const Column(
                      children: [
                        Text('ज्योतिष दर्शन', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: AppTheme.gold, letterSpacing: 1.5)),
                        SizedBox(height: 8),
                        Text('JYOTISH DARSHAN', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.mutedText, letterSpacing: 4)),
                        SizedBox(height: 8),
                        Text('आपके भविष्य का दिव्य दर्पण', style: TextStyle(fontSize: 13, color: AppTheme.mutedText)),
                      ],
                    ),
                  ),
                ),
                if (_syncStatusText.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    _syncStatusText,
                    style: const TextStyle(fontSize: 12, color: AppTheme.mutedText),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            bottom: 48, left: 0, right: 0,
            child: FadeTransition(
              opacity: _textOpacity,
              child: const Column(
                children: [
                  Text('Powered by Vedic Astrology', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppTheme.mutedText, letterSpacing: 1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _CosmicPainter extends CustomPainter {
  final double progress;
  _CosmicPainter(this.progress);

  static final _rng = math.Random(42);
  static final List<List<double>> _stars = List.generate(
    80,
    (_) => [_rng.nextDouble(), _rng.nextDouble(), _rng.nextDouble() * 2 + 0.5, _rng.nextDouble() * 0.3 + 0.1, _rng.nextDouble()],
  );

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..shader = const RadialGradient(
      center: Alignment.center,
      colors: [Color(0xFF0D1020), AppTheme.nightSky],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bg);

    for (final s in _stars) {
      final twinkle = (math.sin((progress * s[3] + s[4]) * 2 * math.pi) + 1) / 2;
      canvas.drawCircle(
        Offset(s[0] * size.width, s[1] * size.height), s[2],
        Paint()..color = AppTheme.starWhite.withValues(alpha: 0.3 + twinkle * 0.7),
      );
    }

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..shader = RadialGradient(
        center: const Alignment(0, -0.2),
        colors: [AppTheme.saffron.withValues(alpha: 0.08), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(_CosmicPainter old) => true;
}
