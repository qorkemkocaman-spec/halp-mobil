import 'package:flutter/material.dart';
import '../theme/halp_theme.dart';
import 'halp_mascot.dart';

/// Oyun içi kompakt Halp konuşma çubuğu — oyun alanını daraltmadan net sesli/görsel rehberlik sunar
class HalpSpeechBar extends StatelessWidget {
  final String message;
  final String? title;
  final HalpMood mood;
  final VoidCallback? onGuideTap;
  final VoidCallback? onReplayTap;
  final Color accentColor;

  const HalpSpeechBar({
    super.key,
    required this.message,
    this.title,
    this.mood = HalpMood.mutlu,
    this.onGuideTap,
    this.onReplayTap,
    this.accentColor = HalpTheme.mintGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withValues(alpha: 0.7), width: 2.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          HalpMascotWidget(size: 40, mood: mood, faceOnly: true),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null && title!.isNotEmpty)
                  Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: accentColor,
                    ),
                  ),
                Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: HalpTheme.textDark,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          if (onReplayTap != null)
            IconButton(
              onPressed: onReplayTap,
              visualDensity: VisualDensity.compact,
              tooltip: 'Tekrar Dinle',
              icon: Icon(Icons.volume_up_rounded, color: accentColor, size: 24),
            ),
          if (onGuideTap != null)
            InkWell(
              onTap: onGuideTap,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1C2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD98A00), width: 2),
                ),
                child: const Icon(
                  Icons.question_mark_rounded,
                  size: 22,
                  color: Color(0xFF9C5800),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
