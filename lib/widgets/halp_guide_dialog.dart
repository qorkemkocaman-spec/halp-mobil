import 'package:flutter/material.dart';
import '../data/guides_data.dart';
import '../services/audio_service.dart';
import '../theme/halp_theme.dart';
import 'halp_mascot.dart';

/// Evrensel "Nasıl Oynanır?" Halp Sesli Rehber Penceresi
/// - Eğitici "Dinlemeden Geçme" kilidi: Halp anlatırken "Anladım, Başlayalım!"
///   ve arka plan kapatması kilitli kalır; ses bitince veya sessiz modda anında açılır.
class HalpGuideDialog extends StatefulWidget {
  final GameGuide guide;

  const HalpGuideDialog({super.key, required this.guide});

  static Future<void> show(BuildContext context, String gameId) async {
    final guide = GuidesData.byId(gameId);
    if (guide == null) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => HalpGuideDialog(guide: guide),
    );
  }

  @override
  State<HalpGuideDialog> createState() => _HalpGuideDialogState();
}

class _HalpGuideDialogState extends State<HalpGuideDialog> {
  final _audio = HalpAudioService.instance;
  bool _hasListenedOnce = false;

  @override
  void initState() {
    super.initState();
    _playGuideVoice();
  }

  void _playGuideVoice() {
    _audio.speakClip(widget.guide.audioClip);
  }

  @override
  Widget build(BuildContext context) {
    final guide = widget.guide;
    return ValueListenableBuilder<bool>(
      valueListenable: _audio.isSpeaking,
      builder: (context, speaking, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: _audio.soundEnabled,
          builder: (context, enabled, _) {
            final locked = enabled && speaking;
            if (locked) _hasListenedOnce = true;

            return PopScope(
              canPop: !locked,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) _audio.stopVoice();
              },
              child: Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: HalpTheme.bgCream,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: guide.themeColor, width: 3.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x331E293B),
                          blurRadius: 24,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              const HalpMascotWidget(
                                size: 68,
                                mood: HalpMood.mutlu,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      guide.subtitle,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: guide.themeColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      guide.title,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900,
                                        color: HalpTheme.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ...List.generate(guide.steps.length, (i) {
                            final step = guide.steps[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: HalpTheme.borderWarm,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: guide.themeColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${i + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    step.icon,
                                    style: const TextStyle(fontSize: 26),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          step.title,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                            color: HalpTheme.textDark,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          step.description,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: HalpTheme.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (locked)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3C4),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: const Color(0xFFF59E0B), width: 2),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('🎧', style: TextStyle(fontSize: 18)),
                                  SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Halp anlatıyor... Bitince oyuna başlayabilirsin!',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF92400E),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (_hasListenedOnce)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: const Color(0xFF22C55E), width: 2),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('✅', style: TextStyle(fontSize: 16)),
                                  SizedBox(width: 8),
                                  Text(
                                    'Dinledin! Şimdi başlayabilirsin!',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF166534),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Row(
                            children: [
                              SizedBox(
                                height: 56,
                                child: OutlinedButton.icon(
                                  onPressed: locked ? null : _playGuideVoice,
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: locked
                                          ? Colors.grey.shade300
                                          : guide.themeColor,
                                      width: 2.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14),
                                  ),
                                  icon: const Text('🔊',
                                      style: TextStyle(fontSize: 18)),
                                  label: const Text(
                                    'Dinle',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: HalpTheme.textDark,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: SizedBox(
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: locked
                                        ? null
                                        : () {
                                            _audio.playTap();
                                            _audio.stopVoice();
                                            Navigator.of(context).pop();
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: guide.themeColor,
                                      disabledBackgroundColor:
                                          Colors.grey.shade300,
                                      foregroundColor: Colors.white,
                                      disabledForegroundColor:
                                          Colors.grey.shade700,
                                    ),
                                    child: Text(
                                      locked
                                          ? '🎧 Halp anlatıyor...'
                                          : '▶ Anladım, Başlayalım!',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
