import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/data_loader.dart';
import '../theme/halp_theme.dart';
import '../widgets/halp_mascot.dart';

/// 💡 Halp'in Bilgi Dünyası — 100 Çevrimdışı Sesli Bilgi + "Dinlemeden Geçme" Kilidi
class FactsScreen extends StatefulWidget {
  const FactsScreen({super.key});

  @override
  State<FactsScreen> createState() => _FactsScreenState();
}

class _FactsScreenState extends State<FactsScreen> {
  static const _categories = [
    ('tumu', '🌟 Tümü'),
    ('hayvanlar', '🐾 Hayvanlar'),
    ('uzay', '🪐 Uzay'),
    ('doga', '🌿 Doğa'),
    ('meyveler', '🍎 Sağlık'),
    ('vucut', '🧠 Vücut'),
    ('turkiye', '🇹🇷 Türkiye'),
    ('dinozor', '🦕 Dinozorlar'),
  ];

  final _audio = HalpAudioService.instance;
  final _loader = HalpDataLoader.instance;
  String _selectedCat = 'tumu';
  HalpFact? _activeFact;

  @override
  void dispose() {
    _audio.stopVoice();
    super.dispose();
  }

  List<HalpFact> get _filtered => _selectedCat == 'tumu'
      ? _loader.facts
      : _loader.facts.where((f) => f.category == _selectedCat).toList();

  void _listenFact(HalpFact fact) {
    setState(() => _activeFact = fact);
    _audio.speakClip(fact.audioClip);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _audio.isSpeaking,
      builder: (context, speaking, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: _audio.soundEnabled,
          builder: (context, enabled, _) {
            final locked = enabled && speaking;
            final list = _filtered;

            return PopScope(
              canPop: !locked,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) _audio.stopVoice();
              },
              child: Scaffold(
                backgroundColor: HalpTheme.bgCream,
                body: SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: locked
                                  ? null
                                  : () {
                                      _audio.playTap();
                                      Navigator.of(context).pop();
                                    },
                              borderRadius: BorderRadius.circular(16),
                              child: Opacity(
                                opacity: locked ? 0.45 : 1,
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                        color: HalpTheme.borderWarm, width: 2),
                                  ),
                                  child: const Text('⬅️',
                                      style: TextStyle(fontSize: 22)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '💡 100 Sesli Bilgi',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      color: HalpTheme.textDark,
                                    ),
                                  ),
                                  Text(
                                    locked
                                        ? '🎧 Halp anlatıyor... Bitince diğerini seç!'
                                        : 'Dokun ve Halp’in sesiyle dinle!',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: locked
                                          ? const Color(0xFFD97706)
                                          : HalpTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_activeFact != null)
                        Container(
                          margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border:
                                Border.all(color: HalpTheme.skyBlue, width: 2.5),
                          ),
                          child: Row(
                            children: [
                              HalpMascotWidget(
                                size: 54,
                                mood:
                                    locked ? HalpMood.sevinc : HalpMood.mutlu,
                                faceOnly: true,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _activeFact!.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                        color: HalpTheme.skyBlue,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      _activeFact!.text,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        color: HalpTheme.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 6),
                          itemBuilder: (context, idx) {
                            final cat = _categories[idx];
                            final sel = cat.$1 == _selectedCat;
                            return InkWell(
                              onTap: locked
                                  ? null
                                  : () {
                                      _audio.playTap();
                                      setState(() => _selectedCat = cat.$1);
                                    },
                              borderRadius: BorderRadius.circular(18),
                              child: Opacity(
                                opacity: locked && !sel ? 0.5 : 1,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color:
                                        sel ? HalpTheme.skyBlue : Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: sel
                                          ? HalpTheme.skyBlue
                                          : HalpTheme.borderWarm,
                                      width: 2,
                                    ),
                                  ),
                                  child: Text(
                                    cat.$2,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                      color: sel
                                          ? Colors.white
                                          : HalpTheme.textDark,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                          itemCount: list.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, idx) {
                            final fact = list[idx];
                            final isPlayingThis = _activeFact?.id == fact.id &&
                                locked;
                            return InkWell(
                              onTap: locked ? null : () => _listenFact(fact),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isPlayingThis
                                      ? const Color(0xFFE8F6FF)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isPlayingThis
                                        ? HalpTheme.skyBlue
                                        : HalpTheme.borderWarm,
                                    width: isPlayingThis ? 2.8 : 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isPlayingThis
                                            ? HalpTheme.skyBlue
                                            : const Color(0xFFFFF3C4),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        isPlayingThis ? '🎧' : '🔊',
                                        style: const TextStyle(fontSize: 20),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            fact.title,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w900,
                                              color: HalpTheme.textDark,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            fact.text,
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
                              ),
                            );
                          },
                        ),
                      ),
                    ],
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
