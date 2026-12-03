import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../services/audio_service.dart';
import '../../services/data_loader.dart';
import '../../services/storage_service.dart';
import '../../theme/halp_theme.dart';
import '../../widgets/halp_guide_dialog.dart';
import '../../widgets/halp_mascot.dart';
import '../../widgets/halp_speech_bar.dart';
import '../../widgets/halp_victory_dialog.dart';

class _HafizaWorld {
  final String id;
  final String name;
  final String shortName;
  final String pairBadge;
  final int startLevel;
  final int endLevel;
  final Color accent;
  final Color bg;

  const _HafizaWorld({
    required this.id,
    required this.name,
    required this.shortName,
    required this.pairBadge,
    required this.startLevel,
    required this.endLevel,
    required this.accent,
    required this.bg,
  });
}

class _HafizaLevel {
  final int no;
  final String worldId;
  final int pairs;
  final int columns;
  final int previewMs;
  final int target3Sec;
  final int target2Sec;

  const _HafizaLevel({
    required this.no,
    required this.worldId,
    required this.pairs,
    required this.columns,
    required this.previewMs,
    required this.target3Sec,
    required this.target2Sec,
  });
}

class _MemoryCardData {
  final String id;
  final String label;
  final String factTitle;
  final String factText;
  final String audioClip;
  final String svg;

  const _MemoryCardData({
    required this.id,
    required this.label,
    required this.factTitle,
    required this.factText,
    required this.audioClip,
    required this.svg,
  });
}

class _BoardCard {
  final _MemoryCardData data;
  bool isOpen;
  bool isMatched = false;
  bool isHinted = false;

  _BoardCard({
    required this.data,
    this.isOpen = true,
  });
}

/// 3. Oyun — 60 Bölümlü Hafıza ve Bilgi Eşleştirme (4 Tema + Gerçek Halp Sesli Bilgiler)
class HafizaGameScreen extends StatefulWidget {
  const HafizaGameScreen({super.key});

  @override
  State<HafizaGameScreen> createState() => _HafizaGameScreenState();
}

class _HafizaGameScreenState extends State<HafizaGameScreen> {
  static const int _worldUnlockTarget = 5;

  static const List<_HafizaWorld> _worlds = [
    _HafizaWorld(
      id: 'dunya-1',
      name: 'Minik Kaşifler',
      shortName: 'Kaşifler',
      pairBadge: '2–4 Çift',
      startLevel: 1,
      endLevel: 20,
      accent: Color(0xFF7B61FF),
      bg: Color(0xFFF1ECFF),
    ),
    _HafizaWorld(
      id: 'dunya-2',
      name: 'Bilgi Ormanı',
      shortName: 'Orman',
      pairBadge: '6–8 Çift',
      startLevel: 21,
      endLevel: 40,
      accent: Color(0xFF16A34A),
      bg: Color(0xFFE9FCEB),
    ),
    _HafizaWorld(
      id: 'dunya-3',
      name: 'Süper Galaksi',
      shortName: 'Galaksi',
      pairBadge: '8–10 Çift',
      startLevel: 41,
      endLevel: 60,
      accent: Color(0xFF2563EB),
      bg: Color(0xFFEAF2FF),
    ),
  ];

  late final List<_HafizaLevel> _levels = _buildLevels();
  final _audio = HalpAudioService.instance;
  final _storage = HalpStorageService.instance;
  final _loader = HalpDataLoader.instance;
  final _rng = Random();

  bool _inGame = false;
  bool _guideShownOnce = false;
  String _selectedWorldId = 'dunya-1';
  String? _mapWarning;

  late _HafizaLevel _currentLevel = _levels.first;
  List<_BoardCard> _cards = [];
  List<int> _openIndices = [];
  int _matchedPairs = 0;
  int _moves = 0;
  int _streak = 0;
  bool _boardLocked = false;
  bool _finished = false;
  bool _peekUsed = false;
  bool _inPreview = false;
  int _elapsedSec = 0;

  Timer? _clockTimer;
  Timer? _previewTimer;
  Timer? _mismatchTimer;
  Timer? _hintTimer;

  String _speechTitle = '';
  String _speechText = '';
  String? _lastFactClip;
  HalpMood _halpMood = HalpMood.mutlu;

  static List<_HafizaLevel> _buildLevels() {
    final list = <_HafizaLevel>[];
    for (int i = 0; i < 20; i++) {
      final no = 1 + i;
      int pairs = 2, cols = 2, prevMs = 2400, h3 = 18;
      if (no >= 5 && no <= 10) {
        pairs = 3; cols = 3; prevMs = 2800; h3 = 28;
      } else if (no >= 11) {
        pairs = 4; cols = 4; prevMs = 3200; h3 = 38;
      }
      list.add(_HafizaLevel(
        no: no,
        worldId: 'dunya-1',
        pairs: pairs,
        columns: cols,
        previewMs: prevMs,
        target3Sec: h3,
        target2Sec: (h3 * 1.75).round(),
      ));
    }
    for (int i = 0; i < 20; i++) {
      final no = 21 + i;
      final six = no <= 30;
      final h3 = six ? 56 : 78;
      list.add(_HafizaLevel(
        no: no,
        worldId: 'dunya-2',
        pairs: six ? 6 : 8,
        columns: 4,
        previewMs: six ? 3500 : 4000,
        target3Sec: h3,
        target2Sec: (h3 * 1.7).round(),
      ));
    }
    for (int i = 0; i < 20; i++) {
      final no = 41 + i;
      final eight = no <= 50;
      final h3 = eight ? 64 : 96;
      list.add(_HafizaLevel(
        no: no,
        worldId: 'dunya-3',
        pairs: eight ? 8 : 10,
        columns: eight ? 4 : 5,
        previewMs: eight ? 3000 : 4200,
        target3Sec: h3,
        target2Sec: (h3 * 1.65).round(),
      ));
    }
    return list;
  }

  List<_MemoryCardData> _cardsForTheme(String themeId) {
    _MemoryCardData fromFact(String id, String label) {
      final f = _loader.factById(id);
      return _MemoryCardData(
        id: id,
        label: label,
        factTitle: f?.title ?? label,
        factText: f?.text ?? label,
        audioClip: f?.audioClip ?? 'bilgi_$id',
        svg: _loader.hafizaSvgs[id] ?? '',
      );
    }

    switch (themeId) {
      case 'meyveler':
        return [
          fromFact('m1', 'Elma'),
          fromFact('m2', 'Çilek'),
          fromFact('m3', 'Portakal'),
          fromFact('m4', 'Karpuz'),
          fromFact('m5', 'Muz'),
          fromFact('m6', 'Havuç'),
          fromFact('d2', 'Su Damlası'),
          fromFact('d4', 'Bulut'),
          fromFact('v1', 'Kalp'),
          fromFact('v3', 'Gülümse'),
        ];
      case 'uzay':
        return [
          fromFact('u1', 'Güneş'),
          fromFact('u2', 'Dünya'),
          fromFact('u3', 'Ay'),
          fromFact('u4', 'Gökkuşağı'),
          fromFact('u5', 'Mars'),
          fromFact('v2', 'Parmak İzi'),
          fromFact('t1', 'Ankara'),
          fromFact('t2', 'Van Gölü'),
          fromFact('t3', 'Ağrı Dağı'),
          fromFact('t4', 'İstanbul'),
        ];
      case 'mitoloji':
        final mitos = _loader.mitolojiCards;
        if (mitos.length >= 10) {
          return mitos
              .map((c) => _MemoryCardData(
                    id: c.id,
                    label: c.name,
                    factTitle: '${c.name} — ${c.subtitle}',
                    factText: c.story,
                    audioClip: c.audioClip,
                    svg: c.svg,
                  ))
              .toList();
        }
        return _cardsForTheme('hayvanlar');
      case 'hayvanlar':
      default:
        return [
          fromFact('h1', 'Ahtapot'),
          fromFact('h2', 'Arı'),
          fromFact('h3', 'Baykuş'),
          fromFact('h4', 'Fil'),
          fromFact('h5', 'Penguen'),
          fromFact('h6', 'Kurbağa'),
          fromFact('h7', 'Zürafa'),
          fromFact('h8', 'Kelebek'),
          fromFact('d1', 'Ağaç'),
          fromFact('d3', 'Kar Tanesi'),
        ];
    }
  }

  @override
  void dispose() {
    _clearTimers();
    _audio.stopVoice();
    super.dispose();
  }

  void _clearTimers() {
    _clockTimer?.cancel();
    _previewTimer?.cancel();
    _mismatchTimer?.cancel();
    _hintTimer?.cancel();
    _clockTimer = null;
    _previewTimer = null;
    _mismatchTimer = null;
    _hintTimer = null;
  }

  int _levelStars(int no) => _storage.hafizaStars[no] ?? 0;

  int _worldCompletedCount(_HafizaWorld w) {
    int c = 0;
    for (int i = w.startLevel; i <= w.endLevel; i++) {
      if (_levelStars(i) > 0) c++;
    }
    return c;
  }

  int _worldStars(_HafizaWorld w) {
    int s = 0;
    for (int i = w.startLevel; i <= w.endLevel; i++) {
      s += _levelStars(i);
    }
    return s;
  }

  bool _isWorldUnlocked(_HafizaWorld w) {
    final idx = _worlds.indexOf(w);
    if (idx <= 0) return true;
    return _worldCompletedCount(_worlds[idx - 1]) >= _worldUnlockTarget;
  }

  bool _isLevelUnlocked(int no) {
    final lvl = _levels[no - 1];
    final w = _worlds.firstWhere((x) => x.id == lvl.worldId);
    if (!_isWorldUnlocked(w)) return false;
    return no == w.startLevel || _levelStars(no - 1) > 0;
  }

  int _nextLevel(_HafizaWorld w) {
    for (int i = w.startLevel; i <= w.endLevel; i++) {
      if (_levelStars(i) == 0 && _isLevelUnlocked(i)) return i;
    }
    return w.endLevel;
  }

  int _liveStars() {
    if (_elapsedSec <= _currentLevel.target3Sec) return 3;
    if (_elapsedSec <= _currentLevel.target2Sec) return 2;
    return 1;
  }

  String _formatTime(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _startLevel(int no) async {
    _clearTimers();
    _audio.stopVoice();

    final lvl = _levels[(no - 1).clamp(0, _levels.length - 1)];
    final pool = List<_MemoryCardData>.from(_cardsForTheme(_storage.hafizaTheme))
      ..shuffle(_rng);
    final chosen = pool.take(lvl.pairs).toList();
    final deck = <_BoardCard>[];
    for (final c in chosen) {
      deck.add(_BoardCard(data: c, isOpen: true));
      deck.add(_BoardCard(data: c, isOpen: true));
    }
    deck.shuffle(_rng);

    setState(() {
      _inGame = true;
      _currentLevel = lvl;
      _selectedWorldId = lvl.worldId;
      _cards = deck;
      _openIndices = [];
      _matchedPairs = 0;
      _moves = 0;
      _streak = 0;
      _boardLocked = true;
      _finished = false;
      _peekUsed = false;
      _inPreview = true;
      _elapsedSec = 0;
      _speechTitle = '';
      _lastFactClip = null;
      _halpMood = HalpMood.merakli;
      _speechText =
          '${_storage.displayName}, kartların yerini aklında tut! Başlıyoruz!';
    });

    if (!_guideShownOnce) {
      _guideShownOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await HalpGuideDialog.show(context, 'hafiza');
        if (mounted) _beginPreviewCountdown();
      });
    } else {
      _audio.speakClip('basla');
      _beginPreviewCountdown();
    }
  }

  void _beginPreviewCountdown() {
    _previewTimer?.cancel();
    _previewTimer = Timer(Duration(milliseconds: _currentLevel.previewMs), () {
      if (!mounted) return;
      setState(() {
        for (final c in _cards) {
          c.isOpen = false;
        }
        _inPreview = false;
        _boardLocked = false;
        _halpMood = HalpMood.mutlu;
        _speechText =
            'Hadi ${_storage.displayName}, eşleşen iki kartı bul ve Halp’ten bilgi öğren!';
      });
      _clockTimer?.cancel();
      _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!_finished && mounted) {
          setState(() => _elapsedSec += 1);
        }
      });
    });
  }

  void _onCardTap(int idx) {
    if (_boardLocked || _finished) return;
    final card = _cards[idx];
    if (card.isMatched || card.isOpen) return;

    _audio.playTap();
    setState(() {
      card.isOpen = true;
      card.isHinted = false;
      _openIndices.add(idx);
    });

    if (_openIndices.length < 2) return;

    _moves += 1;
    final i1 = _openIndices[0];
    final i2 = _openIndices[1];
    final c1 = _cards[i1];
    final c2 = _cards[i2];

    if (c1.data.id == c2.data.id) {
      // EŞLEŞME!
      _audio.playPlace();
      setState(() {
        c1.isMatched = true;
        c2.isMatched = true;
        _matchedPairs += 1;
        _streak += 1;
        _openIndices = [];
        _halpMood = HalpMood.sevinc;
        _speechTitle = '💡 ${c1.data.factTitle}';
        _speechText = c1.data.factText;
        _lastFactClip = c1.data.audioClip;
      });

      if (_matchedPairs >= _currentLevel.pairs) {
        _completeLevel(c1.data);
      } else {
        _audio.speakClip(c1.data.audioClip);
      }
    } else {
      // EŞLEŞMEDİ — nazik geri kapat
      _audio.playGentleNudge();
      setState(() {
        _streak = 0;
        _boardLocked = true;
      });
      _mismatchTimer?.cancel();
      _mismatchTimer = Timer(const Duration(milliseconds: 760), () {
        if (!mounted) return;
        setState(() {
          c1.isOpen = false;
          c2.isOpen = false;
          _openIndices = [];
          _boardLocked = false;
        });
      });
    }
  }

  void _useHint() {
    if (_boardLocked || _finished) return;
    int t1 = -1, t2 = -1;
    if (_openIndices.length == 1) {
      t1 = _openIndices.first;
      final id = _cards[t1].data.id;
      t2 = _cards.indexWhere((c) => !c.isMatched && c.data.id == id && _cards.indexOf(c) != t1);
    } else {
      for (int i = 0; i < _cards.length; i++) {
        if (_cards[i].isMatched) continue;
        for (int j = i + 1; j < _cards.length; j++) {
          if (!_cards[j].isMatched && _cards[j].data.id == _cards[i].data.id) {
            t1 = i;
            t2 = j;
            break;
          }
        }
        if (t1 != -1) break;
      }
    }
    if (t1 == -1 || t2 == -1) return;

    final wasT1Open = _cards[t1].isOpen;
    _audio.playHint();
    _audio.speakClip('ipucu');
    setState(() {
      _boardLocked = true;
      _cards[t1].isOpen = true;
      _cards[t1].isHinted = true;
      _cards[t2].isOpen = true;
      _cards[t2].isHinted = true;
      _halpMood = HalpMood.merakli;
      _speechTitle = '';
      _speechText =
          'İşte benden sana küçük bir ipucu, ${_storage.displayName}! Bu iki karta dikkatlice bak!';
    });

    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() {
        if (!wasT1Open) _cards[t1].isOpen = false;
        _cards[t2].isOpen = false;
        _cards[t1].isHinted = false;
        _cards[t2].isHinted = false;
        _boardLocked = false;
      });
    });
  }

  void _quickPeek() {
    if (_boardLocked || _finished || _peekUsed) return;
    _audio.playTap();
    final alreadyOpen = Set<int>.from(_openIndices);
    setState(() {
      _peekUsed = true;
      _boardLocked = true;
      for (final c in _cards) {
        if (!c.isMatched) c.isOpen = true;
      }
      _halpMood = HalpMood.merakli;
      _speechText = 'Hızlıca bak ${_storage.displayName}, yerlerini hatırla!';
    });
    _previewTimer?.cancel();
    _previewTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < _cards.length; i++) {
          if (!_cards[i].isMatched && !alreadyOpen.contains(i)) {
            _cards[i].isOpen = false;
          }
        }
        _boardLocked = false;
      });
    });
  }

  Future<void> _completeLevel(_MemoryCardData lastCard) async {
    _finished = true;
    _clearTimers();

    final starsEarned = _liveStars();
    final diff = await _storage.recordHafizaLevel(_currentLevel.no, starsEarned);

    if (!mounted) return;
    final nextNo = _currentLevel.no < 60 ? _currentLevel.no + 1 : null;
    final canGoNext = nextNo != null && _isLevelUnlocked(nextNo);

    final action = await HalpVictoryDialog.show(
      context,
      stars: starsEarned,
      title: starsEarned == 3
          ? 'Şampiyonsun ${_storage.displayName}!'
          : (starsEarned == 2
              ? 'Harikasın ${_storage.displayName}!'
              : 'Aferin ${_storage.displayName}!'),
      subtitle:
          '⏱ ${_formatTime(_elapsedSec)} • $_moves Hamle • $starsEarned Yıldız${diff > 0 ? ' (+$diff ortak yıldız)' : ''}',
      infoTitle: 'Halp’in Bilgisi: ${lastCard.factTitle} 💡',
      infoText: lastCard.factText,
      infoAudioClip: lastCard.audioClip,
      showNextButton: canGoNext,
      nextButtonLabel: canGoNext ? 'Bölüm $nextNo ▶' : 'Tamamlandı!',
    );

    if (!mounted) return;
    if (action == VictoryAction.next && canGoNext) {
      _startLevel(nextNo);
    } else if (action == VictoryAction.replay) {
      _startLevel(_currentLevel.no);
    } else {
      _returnToMap();
    }
  }

  void _returnToMap() {
    _clearTimers();
    _audio.stopVoice();
    setState(() => _inGame = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _storage,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: HalpTheme.bgCream,
          body: SafeArea(
            child: _inGame ? _buildGameView() : _buildMapView(),
          ),
        );
      },
    );
  }

  Widget _buildMapView() {
    final w = _worlds.firstWhere(
      (x) => x.id == _selectedWorldId,
      orElse: () => _worlds.first,
    );
    final nextNo = _nextLevel(w);
    const themes = [
      ('hayvanlar', '🐾 Hayvanlar'),
      ('meyveler', '🍎 Meyveler'),
      ('uzay', '🪐 Uzay'),
      ('mitoloji', '🐉 Mitoloji'),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              _circleBtn('⬅️', () {
                _audio.playTap();
                Navigator.of(context).pop();
              }),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  '🧠 Hafıza ve Bilgi',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: HalpTheme.textDark,
                  ),
                ),
              ),
              _starPill(),
              const SizedBox(width: 8),
              _soundBtn(),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tema Seçici + Başla
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: HalpTheme.borderWarm, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '📚 Bilgi Temasını Seç:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: HalpTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: themes.map((t) {
                          final sel = _storage.hafizaTheme == t.$1;
                          return InkWell(
                            onTap: () {
                              _audio.playTap();
                              _storage.setHafizaTheme(t.$1);
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: sel
                                    ? HalpTheme.lavender
                                    : HalpTheme.bgCream,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: sel
                                      ? HalpTheme.lavender
                                      : HalpTheme.borderWarm,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                t.$2,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                  color: sel ? Colors.white : HalpTheme.textDark,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _audio.playTap();
                                _startLevel(nextNo);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: w.accent,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Text('▶️', style: TextStyle(fontSize: 18)),
                              label: Text('Bölüm $nextNo Oyna'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 56,
                            child: OutlinedButton(
                              onPressed: () =>
                                  HalpGuideDialog.show(context, 'hafiza'),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: Color(0xFFD98A00), width: 2.2),
                                backgroundColor: const Color(0xFFFFF8E1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text(
                                '❓ Nasıl?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF9C5800),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Dünya Sekmeleri
                Row(
                  children: _worlds.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final world = entry.value;
                    final unlocked = _isWorldUnlocked(world);
                    final sel = world.id == _selectedWorldId;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: InkWell(
                          onTap: () {
                            if (!unlocked) {
                              final prevDone =
                                  _worldCompletedCount(_worlds[idx - 1]);
                              final left =
                                  (_worldUnlockTarget - prevDone).clamp(1, 5);
                              setState(() {
                                _mapWarning =
                                    '🔒 ${world.name} için önceki dünyadan $left bölüm daha tamamla!';
                              });
                              _audio.playGentleNudge();
                              _audio.speakClip('kilitli');
                              return;
                            }
                            _audio.playTap();
                            setState(() {
                              _mapWarning = null;
                              _selectedWorldId = world.id;
                            });
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 6),
                            decoration: BoxDecoration(
                              color: sel
                                  ? world.accent
                                  : (unlocked
                                      ? Colors.white
                                      : Colors.grey.shade200),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: sel
                                    ? world.accent
                                    : HalpTheme.borderWarm,
                                width: 2.2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  world.shortName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: sel
                                        ? Colors.white
                                        : HalpTheme.textDark,
                                  ),
                                ),
                                Text(
                                  world.pairBadge,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: sel
                                        ? Colors.white.withValues(alpha: 0.9)
                                        : HalpTheme.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  unlocked
                                      ? '★ ${_worldStars(world)}/60'
                                      : '🔒 ${_worldCompletedCount(_worlds[idx - 1])}/$_worldUnlockTarget',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: sel
                                        ? const Color(0xFFFFF3C4)
                                        : HalpTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_mapWarning != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3C4),
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: const Color(0xFFF59E0B), width: 2),
                    ),
                    child: Text(
                      _mapWarning!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                // 20 Bölüm Izgarası
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: w.bg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: w.accent, width: 2.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${w.name} • ${w.pairBadge}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: HalpTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 20,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.95,
                        ),
                        itemBuilder: (context, idx) {
                          final no = w.startLevel + idx;
                          final lvl = _levels[no - 1];
                          final stars = _levelStars(no);
                          final unlocked = _isLevelUnlocked(no);
                          final isNext = unlocked && no == nextNo;
                          return InkWell(
                            onTap: unlocked
                                ? () {
                                    _audio.playTap();
                                    _startLevel(no);
                                  }
                                : () {
                                    _audio.playGentleNudge();
                                    _audio.speakClip('kilitli');
                                  },
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isNext
                                    ? w.accent
                                    : (unlocked
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.5)),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isNext
                                      ? Colors.white
                                      : (stars > 0
                                          ? HalpTheme.sunnyYellow
                                          : HalpTheme.borderWarm),
                                  width: isNext ? 3 : 2,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$no',
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                      color: isNext
                                          ? Colors.white
                                          : HalpTheme.textDark,
                                    ),
                                  ),
                                  Text(
                                    '${lvl.pairs} çift',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: isNext
                                          ? Colors.white.withValues(alpha: 0.9)
                                          : HalpTheme.textMuted,
                                    ),
                                  ),
                                  if (unlocked)
                                    Text(
                                      '★' * stars + '☆' * (3 - stars),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isNext
                                            ? const Color(0xFFFFF3C4)
                                            : HalpTheme.sunnyOrange,
                                      ),
                                    )
                                  else
                                    const Text('🔒',
                                        style: TextStyle(fontSize: 13)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGameView() {
    final starsNow = _liveStars();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              _circleBtn('🗺️', _returnToMap),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: HalpTheme.lavender,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Bölüm ${_currentLevel.no}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: HalpTheme.borderWarm, width: 2),
                ),
                child: Text(
                  '⏱ ${_formatTime(_elapsedSec)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                    color: HalpTheme.textDark,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '★' * starsNow + '☆' * (3 - starsNow),
                style: const TextStyle(
                  fontSize: 17,
                  color: HalpTheme.sunnyOrange,
                ),
              ),
              const Spacer(),
              _soundBtn(),
            ],
          ),
          const SizedBox(height: 8),
          HalpSpeechBar(
            title: _speechTitle.isEmpty ? null : _speechTitle,
            message: _speechText,
            mood: _halpMood,
            accentColor: HalpTheme.lavender,
            onReplayTap: _lastFactClip != null
                ? () => _audio.speakClip(_lastFactClip!)
                : null,
            onGuideTap: () => HalpGuideDialog.show(context, 'hafiza'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '✨ $_matchedPairs / ${_currentLevel.pairs} Çift',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  color: HalpTheme.textDark,
                ),
              ),
              if (_streak >= 2) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEDD5),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: const Color(0xFFF97316), width: 1.5),
                  ),
                  child: Text(
                    '🔥 ${_streak}x Seri!',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFC2410C),
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (_inPreview)
                const Text(
                  '👀 Yerleri aklında tut!',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: HalpTheme.lavender,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Kart Izgarası
          Expanded(
            child: Center(
              child: GridView.builder(
                shrinkWrap: true,
                itemCount: _cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _currentLevel.columns,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: _currentLevel.pairs <= 4 ? 0.88 : 0.82,
                ),
                itemBuilder: (context, idx) => _buildMemoryCard(idx),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _useHint,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HalpTheme.sunnyYellow,
                    foregroundColor: HalpTheme.textDark,
                  ),
                  icon: const Text('💡', style: TextStyle(fontSize: 18)),
                  label: const Text('Halp’e Sor'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 56,
                child: OutlinedButton(
                  onPressed: _peekUsed ? null : _quickPeek,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color:
                          _peekUsed ? Colors.grey.shade300 : HalpTheme.lavender,
                      width: 2.2,
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    '👀 Göz At',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: HalpTheme.textDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _circleBtn('🔄', () {
                _audio.playTap();
                _startLevel(_currentLevel.no);
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryCard(int idx) {
    final card = _cards[idx];
    return GestureDetector(
      onTap: () => _onCardTap(idx),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        transitionBuilder: (child, anim) {
          final rotate = Tween(begin: pi / 2, end: 0.0).animate(anim);
          return AnimatedBuilder(
            animation: rotate,
            child: child,
            builder: (context, ch) => Transform(
              alignment: Alignment.center,
              transform: Matrix4.rotationY(rotate.value),
              child: ch,
            ),
          );
        },
        child: card.isOpen || card.isMatched
            ? Container(
                key: ValueKey('open_$idx'),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: card.isHinted
                        ? HalpTheme.sunnyOrange
                        : (card.isMatched
                            ? HalpTheme.leafGreen
                            : HalpTheme.lavender),
                    width: card.isHinted ? 3.5 : 2.8,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18000000),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: card.data.svg.isNotEmpty
                          ? SvgPicture.string(
                              card.data.svg,
                              fit: BoxFit.contain,
                            )
                          : const Center(
                              child: Text('⭐', style: TextStyle(fontSize: 32)),
                            ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      card.data.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: HalpTheme.textDark,
                      ),
                    ),
                  ],
                ),
              )
            : Container(
                key: ValueKey('closed_$idx'),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF7B61FF), Color(0xFF5B3FD9)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x285B3FD9),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFD95E),
                        size: 36,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _circleBtn(String emoji, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 50,
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: HalpTheme.borderWarm, width: 2),
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 21)),
      ),
    );
  }

  Widget _starPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3C4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF4C45D), width: 2),
      ),
      child: Text(
        '★ ${_storage.starBalance}',
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: Color(0xFF8A4B00),
          fontSize: 15,
        ),
      ),
    );
  }

  Widget _soundBtn() {
    return ValueListenableBuilder<bool>(
      valueListenable: _audio.soundEnabled,
      builder: (context, enabled, _) {
        return _circleBtn(enabled ? '🔊' : '🔇', () {
          final next = _audio.toggleEnabled();
          _storage.setSoundEnabled(next);
        });
      },
    );
  }
}
