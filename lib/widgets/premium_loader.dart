import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:snow_dance/core/theme/app_theme.dart';
import 'package:snow_dance/widgets/snowflake_logo.dart';

class PremiumLoader extends StatelessWidget {
  final bool? isDark;
  
  const PremiumLoader({super.key, this.isDark});

  @override
  Widget build(BuildContext context) {
    final effectiveIsDark = isDark ?? (Theme.of(context).brightness == Brightness.dark);
    final reduceMotion = MediaQuery.reduceMotionOf(context);
    const primaryColor = Color(0xFF00DC82);

    final logo = Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: primaryColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: const Center(
        child: SnowflakeLogo(
          size: 32,
          gradientColors: [Colors.white, Colors.white70],
        ),
      ),
    );

    final label = Text(
      'SNOWDANCE',
      style: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: AppTheme.fontFallbacks,
        color: effectiveIsDark ? Colors.white.withValues(alpha: 0.6) : Colors.black.withValues(alpha: 0.6),
        fontSize: 14,
        letterSpacing: 2.0,
        fontWeight: FontWeight.w500,
      ),
    );

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Pulsing Logo Container
            if (reduceMotion)
              logo
            else
              logo
                  .animate(onPlay: (controller) => controller.repeat(reverse: true))
                  .scale(
                    begin: const Offset(0.88, 0.88),
                    end: const Offset(1, 1),
                    duration: 1000.ms,
                    curve: Curves.easeInOut,
                  ),

            const SizedBox(height: 32),

            // Loading Text
            if (reduceMotion)
              label
            else
              label
                  .animate()
                  .fadeIn(duration: 300.ms, curve: Curves.easeOutCubic)
                  .slideY(begin: 0.15, end: 0, duration: 300.ms, curve: Curves.easeOutCubic),
          ],
        ),
      ),
    );
  }
}

