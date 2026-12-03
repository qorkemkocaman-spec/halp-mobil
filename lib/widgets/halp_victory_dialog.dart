import 'dart:async';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../theme/halp_theme.dart';
import 'halp_mascot.dart';

enum VictoryAction { next, replay, map }

/// Evrensel Zafer & Bilgi Penceresi
/// - Ekranda görünen yıldız sayısı (1/2/3) ile Halp'in okuduğu `zafer_1/2/3`
///   sesi %100 birebir eşleşir.
/// - Eğitici "Dinlemeden Geçme" kilidi: Halp kutlama + eğitici bilgiyi
///   bitirene kadar Sonraki / Tekrar / Harita butonları kilitli kalır.
class HalpVictoryDialog extends StatefulWidget {
  final int stars; // 1..3 (veya 0 ise sadece kutlama)
  final String title;
  final String subtitle;
  final String? heroEmoji;
  final String? infoTitle;
  final String? infoText;
  final String? infoAudioClip;
  final bool showNextButton;
  final String nextButtonLabel;
  final bool playStarVictoryVoice; // false -> harika_1 (tekrar boyama vb.)

  const HalpVictoryDialog({
    super.key,
    required this.stars,
    required this.title,
    required this.subtitle,
    this.heroEmoji,
    this.infoTitle,
    this.infoText,
    this.infoAudioClip,
    this.showNextButton = true,
    this.nextButtonLabel = 'Sonraki Bölüm ▶',
    this.playStarVictoryVoice = true,
  });

  static Future<VictoryAction?> show(
    BuildContext context, {
    required int stars,
    required String title,
    required String subtitle,
    String? heroEmoji,
    String? infoTitle,
    String? infoText,
    String? infoAudioClip,
    bool showNextButton = true,
    String nextButtonLabel = 'Sonraki Bölüm ▶',
    bool playStarVictoryVoice = true,
  }) {
    return showDialog<VictoryAction>(
      context: context,
      barrierDismissible: false,
      builder: (_) => HalpVictoryDialog(
        stars: stars,
        title: title,
        subtitle: subtitle,
        heroEmoji: heroEmoji,
        infoTitle: infoTitle,
        infoText: infoText,
        infoAudioClip: infoAudioClip,
        showNextButton: showNextButton,
        nextButtonLabel: nextButtonLabel,
        playStarVictoryVoice: playStarVictoryVoice,
      ),
    );
  }

  @override
  State<HalpVictoryDialog> createState() => _HalpVictoryDialogState();
}

class _HalpVictoryDialogState extends State<HalpVictoryDialog> {
  final _audio = HalpAudioService.instance;
  late final ConfettiController _confetti;
  Timer? _voiceDelayTimer;
  bool _openingLock = false;
  bool _wasLocked = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _confetti.play();
    _audio.playVictoryFanfare();

    if (_audio.soundEnabled.value) {
      _openingLock = true;
      _wasLocked = true;
      _voiceDelayTimer = Timer(const Duration(milliseconds: 450), () {
        if (!mounted) return;
        setState(() => _openingLock = false);
        if (widget.playStarVictoryVoice && widget.stars >= 1) {
          _audio.speakVictory(
            stars: widget.stars,
            infoClipId: widget.infoAudioClip,
          );
        } else {
          final clips = <String>['harika_1'];
          if (widget.infoAudioClip != null && widget.infoAudioClip!.isNotEmpty) {
            clips.add(widget.infoAudioClip!);
          }
          _audio.speakSequence(clips);
        }
      });
    }
  }

  @override
  void dispose() {
    _voiceDelayTimer?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  void _closeWith(VictoryAction action) {
    _audio.playTap();
    _audio.stopVoice();
    Navigator.of(context).pop(action);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _audio.isSpeaking,
      builder: (context, speaking, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: _audio.soundEnabled,
          builder: (context, enabled, _) {
            final locked = enabled && (speaking || _openingLock);
            if (locked) _wasLocked = true;

            return PopScope(
              canPop: !locked,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) _audio.stopVoice();
              },
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Dialog(
                    backgroundColor: Colors.transparent,
                    insetPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: HalpTheme.bgCream,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: HalpTheme.sunnyYellow,
                            width: 4,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x401E293B),
                              blurRadius: 28,
                              offset: Offset(0, 14),
                            ),
                          ],
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.heroEmoji != null)
                                Text(
                                  widget.heroEmoji!,
                                  style: const TextStyle(fontSize: 48),
                                )
                              else
                                const HalpMascotWidget(
                                  size: 86,
                                  mood: HalpMood.sevinc,
                                ),
                              const SizedBox(height: 8),
                              if (widget.stars > 0)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(3, (idx) {
                                    final filled = idx < widget.stars;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      child: Icon(
                                        filled
                                            ? Icons.star_rounded
                                            : Icons.star_outline_rounded,
                                        size: idx == 1 ? 52 : 44,
                                        color: filled
                                            ? HalpTheme.sunnyYellow
                                            : const Color(0xFFD6CEC0),
                                      ),
                                    );
                                  }),
                                ),
                              const SizedBox(height: 8),
                              Text(
                                widget.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: HalpTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.subtitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: HalpTheme.textMuted,
                                ),
                              ),
                              if (widget.infoText != null &&
                                  widget.infoText!.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: HalpTheme.skyBlue,
                                      width: 2.2,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const HalpMascotWidget(
                                            size: 38,
                                            mood: HalpMood.sevinc,
                                            faceOnly: true,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              widget.infoTitle ??
                                                  'Halp’in Bilgisi 💡',
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w900,
                                                color: HalpTheme.textDark,
                                              ),
                                            ),
                                          ),
                                          if (widget.infoAudioClip != null &&
                                              widget.infoAudioClip!.isNotEmpty)
                                            IconButton(
                                              onPressed: locked
                                                  ? null
                                                  : () => _audio.speakClip(
                                                      widget.infoAudioClip!),
                                              tooltip: 'Bilgiyi tekrar dinle',
                                              icon: const Text('🔊',
                                                  style:
                                                      TextStyle(fontSize: 20)),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        widget.infoText!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: HalpTheme.textDark,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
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
                                      color: const Color(0xFFF59E0B),
                                      width: 2,
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('🎧',
                                          style: TextStyle(fontSize: 18)),
                                      SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'Halp anlatıyor... Bitince devam edebilirsin!',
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
                              else if (_wasLocked)
                                Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(0xFF22C55E),
                                      width: 2,
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('✅',
                                          style: TextStyle(fontSize: 16)),
                                      SizedBox(width: 8),
                                      Text(
                                        'Dinledin! Şimdi devam edebilirsin!',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF166534),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (widget.showNextButton) ...[
                                SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: locked
                                        ? null
                                        : () => _closeWith(VictoryAction.next),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: HalpTheme.leafGreen,
                                      disabledBackgroundColor:
                                          Colors.grey.shade300,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: Text(
                                      locked
                                          ? '🎧 Halp anlatıyor...'
                                          : widget.nextButtonLabel,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 56,
                                      child: OutlinedButton(
                                        onPressed: locked
                                            ? null
                                            : () => _closeWith(
                                                VictoryAction.replay),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                            color: locked
                                                ? Colors.grey.shade300
                                                : HalpTheme.skyBlue,
                                            width: 2.2,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(18),
                                          ),
                                        ),
                                        child: const Text(
                                          '🔄 Tekrar',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            color: HalpTheme.textDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: SizedBox(
                                      height: 56,
                                      child: OutlinedButton(
                                        onPressed: locked
                                            ? null
                                            : () =>
                                                _closeWith(VictoryAction.map),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                            color: locked
                                                ? Colors.grey.shade300
                                                : HalpTheme.sunnyOrange,
                                            width: 2.2,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(18),
                                          ),
                                        ),
                                        child: const Text(
                                          '🗺️ Harita',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            color: HalpTheme.textDark,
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
                  ConfettiWidget(
                    confettiController: _confetti,
                    blastDirectionality: BlastDirectionality.explosive,
                    shouldLoop: false,
                    numberOfParticles: 28,
                    colors: const [
                      HalpTheme.sunnyYellow,
                      HalpTheme.mintGreen,
                      HalpTheme.coralPink,
                      HalpTheme.skyBlue,
                      HalpTheme.lavender,
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
