import 'package:flutter/material.dart';
import '../theme/halp_theme.dart';
import 'halp_mascot.dart';

/// Oyun içi Halp konuşma balonu — Yüz avatarı, başlık/metin, tekrar dinle 🔊 ve ? rehber tuşu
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accentColor.withValues(alpha: 0.65), width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          HalpMascotWidget(size: 46, mood: mood, faceOnly: true),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null && title!.isNotEmpty)
                  Text(
                    title!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: accentColor,
                    ),
                  ),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: HalpTheme.textDark,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          if (onReplayTap != null)
            IconButton(
              onPressed: onReplayTap,
              tooltip: 'Tekrar Dinle',
              icon: const Text('🔊', style: TextStyle(fontSize: 20)),
            ),
          if (onGuideTap != null)
            InkWell(
              onTap: onGuideTap,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1C2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFD98A00), width: 2),
                ),
                child: const Text(
                  '?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF9C5800),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
