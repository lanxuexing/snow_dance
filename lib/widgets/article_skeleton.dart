import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ArticleSkeleton extends StatelessWidget {
  final bool isDark;

  const ArticleSkeleton({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 800;
    final reduceMotion = MediaQuery.reduceMotionOf(context);
    // Define base colors based on theme
    final baseColor = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Author/Date Section mimic
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: baseColor,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 120, height: 14, decoration: BoxDecoration(color: baseColor, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 6),
                Container(width: 80, height: 12, decoration: BoxDecoration(color: baseColor, borderRadius: BorderRadius.circular(4))),
              ],
            ),
          ],
        ),
        SizedBox(height: isMobile ? 28 : 40),

        // Title mimic (H1)
        Container(
          width: double.infinity,
          height: isMobile ? 32 : 40,
          decoration: BoxDecoration(color: baseColor, borderRadius: BorderRadius.circular(8)),
        ),
        const SizedBox(height: 12),
        FractionallySizedBox(
          widthFactor: 0.55,
          child: Container(
            height: isMobile ? 32 : 40,
            decoration: BoxDecoration(color: baseColor, borderRadius: BorderRadius.circular(8)),
          ),
        ),
        SizedBox(height: isMobile ? 28 : 40),

        // Content paragraphs mimic
        _buildParagraph(baseColor),
        _buildParagraph(baseColor),
        _buildCodeBlock(baseColor),
        _buildParagraph(baseColor),
        _buildParagraph(baseColor),
      ],
    );

    return reduceMotion
        ? content
        : content
            .animate(onPlay: (controller) => controller.repeat())
            .shimmer(duration: 1200.ms, color: isDark ? Colors.white10 : Colors.black12);
  }

  Widget _buildParagraph(Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: double.infinity, height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 10),
          Container(width: double.infinity, height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 10),
          Container(width: double.infinity, height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 10),
          FractionallySizedBox(
            widthFactor: 0.65,
            child: Container(height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeBlock(Color color) {
    return Container(
      width: double.infinity,
      height: 120,
      margin: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
