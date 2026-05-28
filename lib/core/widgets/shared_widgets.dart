import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  const ShimmerBox({super.key, required this.width, required this.height, this.borderRadius = 12});

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final baseColor = cs.surface;
    final highlightColor = cs.onSurface.withValues(alpha: 0.06);
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          gradient: LinearGradient(
            colors: [baseColor, highlightColor, baseColor],
            stops: [
              (_anim.value - 0.3).clamp(0.0, 1.0),
              _anim.value.clamp(0.0, 1.0),
              (_anim.value + 0.3).clamp(0.0, 1.0),
            ],
          ),
        ),
      ),
    );
  }
}

class AppErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const AppErrorWidget({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😔', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text('कुछ गलत हुआ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: cs.onSurface)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6), fontSize: 14)),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('पुनः प्रयास')),
            ],
          ],
        ),
      ),
    );
  }
}

class ScoreRing extends StatelessWidget {
  final int score;
  final Color color;
  final double size;
  final double strokeWidth;
  const ScoreRing({super.key, required this.score, required this.color, this.size = 52, this.strokeWidth = 3});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size, height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: score / 100,
            strokeWidth: strokeWidth,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation(color),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$score', style: TextStyle(fontSize: size * 0.26, fontWeight: FontWeight.w700, color: color)),
              Text('%', style: TextStyle(fontSize: size * 0.18, color: color.withValues(alpha: 0.7))),
            ],
          ),
        ],
      ),
    );
  }
}

class BilingualText extends StatelessWidget {
  final String hindi;
  final String english;
  final TextStyle? hindiStyle;
  final TextStyle? englishStyle;
  const BilingualText({super.key, required this.hindi, required this.english, this.hindiStyle, this.englishStyle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(hindi, style: hindiStyle ?? TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
        Text(english, style: englishStyle ?? TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.6))),
      ],
    );
  }
}

class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final double? width;
  const GradientButton({super.key, required this.label, required this.onPressed, this.width});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        splashColor: Colors.white.withValues(alpha: 0.2),
        child: Container(
          width: width ?? double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppTheme.saffronLight, AppTheme.saffronDark]),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: AppTheme.saffron.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: Center(child: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white))),
        ),
      ),
    );
  }
}
