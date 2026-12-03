import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/audio_service.dart';
import '../../services/storage_service.dart';
import '../../theme/halp_theme.dart';
import '../../widgets/halp_game_ui.dart';
import '../../widgets/halp_guide_dialog.dart';
import '../../widgets/halp_mascot.dart';
import '../../widgets/halp_speech_bar.dart';
import '../../widgets/halp_victory_dialog.dart';

class _DinoWorld {
  final String id;
  final String label;
  final String subtitle;
  final int startLevel;
  final int endLevel;
  final Color sand1;
  final Color sand2;
  final Color groundBg;
  final Color accent;

  const _DinoWorld({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.startLevel,
    required this.endLevel,
    required this.sand1,
    required this.sand2,
    required this.groundBg,
    required this.accent,
  });
}

class _DinoInfo {
  final String name;
  final String icon;
  final String fact;
  final String audioClip;

  const _DinoInfo({
    required this.name,
    required this.icon,
    required this.fact,
    required this.audioClip,
  });
}

class _BoneSpot {
  final double x;
  final double y;
  final double angle;
  bool found = false;
  int digHits = 0;

  _BoneSpot({required this.x, required this.y, required this.angle});
}

class _DigHole {
  final Offset center;
  final double radius;
  const _DigHole(this.center, this.radius);
}

class _DustParticle {
  double x;
  double y;
  double vx;
  double vy;
  double radius;
  double life;

  _DustParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.life,
  });
}

/// 1. Oyun — 60 Bölümlü Dinozor Kazı & Fosil Müzesi (Geniş Tam Ekran Native Canvas)
class DinozorGameScreen extends StatefulWidget {
  const DinozorGameScreen({super.key});

  @override
  State<DinozorGameScreen> createState() => _DinozorGameScreenState();
}

class _DinozorGameScreenState extends State<DinozorGameScreen> {
  static const double _cw = 640;
  static const double _ch = 400;
  static const int _totalLevels = 60;
  static const int _worldUnlockTarget = 5;

  static const List<_DinoWorld> _worlds = [
    _DinoWorld(
      id: 'kanyon',
      label: 'Kızıl Kanyon',
      subtitle: 'Bölüm 1–20 • Kumların altındaki dev dinozor kemiklerini kaz!',
      startLevel: 1,
      endLevel: 20,
      sand1: Color(0xFFD97706),
      sand2: Color(0xFFB45309),
      groundBg: Color(0xFFFEF3C7),
      accent: Color(0xFFD97706),
    ),
    _DinoWorld(
      id: 'orman',
      label: 'Dev Orman',
      subtitle: 'Bölüm 21–40 • Yosunlu kayaların altındaki fosilleri keşfet!',
      startLevel: 21,
      endLevel: 40,
      sand1: Color(0xFF15803D),
      sand2: Color(0xFF166534),
      groundBg: Color(0xFFDCFCE7),
      accent: Color(0xFF16A34A),
    ),
    _DinoWorld(
      id: 'volkan',
      label: 'Volkan & Buzul',
      subtitle: 'Bölüm 41–60 • Uçan dinozorlar ve buzul çağı devlerini bul!',
      startLevel: 41,
      endLevel: 60,
      sand1: Color(0xFF991B1B),
      sand2: Color(0xFF7F1D1D),
      groundBg: Color(0xFFFEE2E2),
      accent: Color(0xFFDC2626),
    ),
  ];

  static const List<_DinoInfo> _dinos = [
    _DinoInfo(name: 'T-Rex', icon: '🦖', fact: 'T-Rex, kocaman çenesi ve güçlü bacaklarıyla dinozorların en ünlü kralıdır!', audioClip: 'dino_1'),
    _DinoInfo(name: 'Triceratops', icon: '🦕', fact: 'Triceratops’un başında üç sağlam boynuz ve onu koruyan geniş bir kalkan vardır!', audioClip: 'dino_2'),
    _DinoInfo(name: 'Stegosaurus', icon: '🦕', fact: 'Stegosaurus’un sırtındaki kemik plakalar güneşten ısınmasına yardımcı olurdu!', audioClip: 'dino_3'),
    _DinoInfo(name: 'Brontosaurus', icon: '🦕', fact: 'Brontosaurus çok uzun boynuyla en yüksek ağaçların yapraklarını rahatça yerdi!', audioClip: 'dino_4'),
    _DinoInfo(name: 'Velociraptor', icon: '🦖', fact: 'Velociraptor çok hızlı koşan, tüylü ve son derece akıllı küçük bir dinozordu!', audioClip: 'dino_5'),
    _DinoInfo(name: 'Ankylosaurus', icon: '🐢', fact: 'Ankylosaurus sırtındaki sert zırhı ve güçlü kuyruğuyla kendini koruyan barışçıl bir dinozordu!', audioClip: 'dino_6'),
    _DinoInfo(name: 'Parasaurolophus', icon: '🦕', fact: 'Başındaki uzun ibik sayesinde arkadaşlarına müzik gibi sesler çıkararak haber verirdi!', audioClip: 'dino_7'),
    _DinoInfo(name: 'Spinosaurus', icon: '🦖', fact: 'Spinosaurus sırtındaki yelken şeklindeki yüzgeciyle harika yüzebilen dev bir dinozordu!', audioClip: 'dino_8'),
    _DinoInfo(name: 'Pteranodon', icon: '🦅', fact: 'Pteranodon dev kanatlarıyla antik gökyüzünde rüzgarla süzülen uçan bir sürüngendi!', audioClip: 'dino_9'),
    _DinoInfo(name: 'Plesiosaurus', icon: '🐋', fact: 'Plesiosaurus uzun boynu ve dört paletiyle derin denizlerde yüzen dost canlısı bir devdi!', audioClip: 'dino_10'),
    _DinoInfo(name: 'Tüylü Mamut', icon: '🐘', fact: 'Tüylü Mamut kalın kürkü ve uzun kıvrık dişleriyle Buzul Çağı’nın soğuğunda yaşardı!', audioClip: 'dino_11'),
    _DinoInfo(name: 'Kılıç Dişli Kaplan', icon: '🐯', fact: 'Buzul Çağı’nda yaşamış çok çevik ve güçlü büyük bir tarih öncesi kedisiydi!', audioClip: 'dino_12'),
  ];

  final _audio = HalpAudioService.instance;
  final _storage = HalpStorageService.instance;
  final _rng = Random();

  bool _inGame = false;
  bool _guideShownOnce = false;
  String _selectedWorldId = 'kanyon';
  String? _mapWarning;

  int _currentLevel = 1;
  _DinoInfo _currentDino = _dinos[0];
  List<_BoneSpot> _bones = [];
  final List<_DigHole> _holes = [];
  final List<_DustParticle> _dust = [];
  Offset? _lastDigPoint;
  int _hintCount = 0;
  bool _completed = false;
  String _speechText = '';
  HalpMood _halpMood = HalpMood.mutlu;

  @override
  void dispose() {
    _audio.stopVoice();
    super.dispose();
  }

  _DinoWorld _worldForLevel(int level) {
    for (final w in _worlds) {
      if (level >= w.startLevel && level <= w.endLevel) return w;
    }
    return _worlds.first;
  }

  int _levelStars(int level) => _storage.dinoStars[level] ?? 0;

  int _worldCompletedCount(_DinoWorld w) {
    int count = 0;
    for (int i = w.startLevel; i <= w.endLevel; i++) {
      if (_levelStars(i) > 0) count++;
    }
    return count;
  }

  int _worldStarCount(_DinoWorld w) {
    int sum = 0;
    for (int i = w.startLevel; i <= w.endLevel; i++) {
      sum += _levelStars(i);
    }
    return sum;
  }

  bool _isWorldUnlocked(_DinoWorld w) {
    final idx = _worlds.indexOf(w);
    if (idx <= 0) return true;
    return _worldCompletedCount(_worlds[idx - 1]) >= _worldUnlockTarget;
  }

  bool _isLevelUnlocked(int level) {
    final w = _worldForLevel(level);
    if (!_isWorldUnlocked(w)) return false;
    return level == w.startLevel || _levelStars(level - 1) > 0;
  }

  int _nextPlayableLevel(_DinoWorld w) {
    for (int i = w.startLevel; i <= w.endLevel; i++) {
      if (_levelStars(i) == 0 && _isLevelUnlocked(i)) return i;
    }
    return w.endLevel;
  }

  Future<void> _startLevel(int level) async {
    _audio.stopVoice();
    final clamped = level.clamp(1, _totalLevels);
    final dino = _dinos[(clamped - 1) % _dinos.length];
    final boneCount = clamped <= 20 ? 3 : (clamped <= 40 ? 4 : 5);
    const anchors = [
      [145.0, 130.0],
      [495.0, 135.0],
      [320.0, 225.0],
      [160.0, 295.0],
      [485.0, 295.0],
    ];

    final bones = <_BoneSpot>[];
    for (int idx = 0; idx < boneCount; idx++) {
      final bx = anchors[idx][0] + ((clamped * 19 + idx * 31) % 36) - 18;
      final by = anchors[idx][1] + ((clamped * 13 + idx * 23) % 28) - 14;
      final angle = ((clamped + idx * 2) % 6) * 0.4 - 0.8;
      bones.add(_BoneSpot(x: bx, y: by, angle: angle));
    }

    setState(() {
      _inGame = true;
      _currentLevel = clamped;
      _selectedWorldId = _worldForLevel(clamped).id;
      _currentDino = dino;
      _bones = bones;
      _holes.clear();
      _dust.clear();
      _lastDigPoint = null;
      _hintCount = 0;
      _completed = false;
      _halpMood = HalpMood.mutlu;
      _speechText = '${dino.name} fosilini arıyoruz! Parmağınla veya fareyle kumu kaz!';
    });

    if (!_guideShownOnce) {
      _guideShownOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) HalpGuideDialog.show(context, 'dinozor');
      });
    } else {
      _audio.speakClip('basla');
    }
  }

  void _returnToMap() {
    _audio.stopVoice();
    setState(() {
      _inGame = false;
      _selectedWorldId = _worldForLevel(_currentLevel).id;
    });
  }

  void _digAt(Offset pt, {double radius = 38}) {
    if (_completed) return;
    _holes.add(_DigHole(pt, radius));
    if (_holes.length > 700) _holes.removeAt(0);

    for (int i = 0; i < 3; i++) {
      _dust.add(_DustParticle(
        x: pt.dx,
        y: pt.dy,
        vx: (_rng.nextDouble() - 0.5) * 14,
        vy: (_rng.nextDouble() - 0.5) * 14,
        radius: 3 + _rng.nextDouble() * 4,
        life: 1.0,
      ));
    }
    for (int i = _dust.length - 1; i >= 0; i--) {
      final d = _dust[i];
      d.x += d.vx * 0.35;
      d.y += d.vy * 0.35;
      d.life -= 0.12;
      if (d.life <= 0) _dust.removeAt(i);
    }

    bool foundNew = false;
    for (final bone in _bones) {
      if (bone.found) continue;
      final dist = (Offset(bone.x, bone.y) - pt).distance;
      if (dist < 48) {
        bone.digHits += 1;
        if (bone.digHits >= 2) {
          bone.found = true;
          foundNew = true;
          _holes.add(_DigHole(Offset(bone.x, bone.y), 56));
        }
      }
    }

    if (foundNew) {
      _audio.playPlace();
      final remaining = _bones.where((b) => !b.found).length;
      if (remaining > 0) {
        _halpMood = HalpMood.sevinc;
        _speechText =
            'Harika ${_storage.displayName}! Bir fosil kemiği buldun, $remaining kemik kaldı!';
      } else {
        _completeLevel();
      }
    }
    setState(() {});
  }

  void _handlePointer(Offset localPos, Size canvasSize, bool isStart) {
    if (_completed || canvasSize.width <= 0 || canvasSize.height <= 0) return;
    final pt = Offset(
      (localPos.dx / canvasSize.width) * _cw,
      (localPos.dy / canvasSize.height) * _ch,
    );
    if (isStart) {
      _lastDigPoint = pt;
      _digAt(pt, radius: 42);
      return;
    }
    if (_lastDigPoint != null) {
      final dist = (pt - _lastDigPoint!).distance;
      if (dist > 20) {
        final steps = (dist / 18).ceil().clamp(1, 8);
        for (int i = 1; i < steps; i++) {
          final t = i / steps;
          final interp = Offset(
            _lastDigPoint!.dx + (pt.dx - _lastDigPoint!.dx) * t,
            _lastDigPoint!.dy + (pt.dy - _lastDigPoint!.dy) * t,
          );
          _digAt(interp, radius: 38);
        }
      }
    }
    _lastDigPoint = pt;
    _digAt(pt, radius: 38);
  }

  void _useHint() {
    if (_completed) return;
    final target = _bones.where((b) => !b.found).firstOrNull;
    if (target == null) return;
    _hintCount += 1;
    target.digHits = 3;
    _audio.playHint();
    _digAt(Offset(target.x, target.y), radius: 56);
  }

  Future<void> _completeLevel() async {
    if (_completed) return;
    _completed = true;
    final starsEarned = _hintCount == 0 ? 3 : (_hintCount == 1 ? 2 : 1);
    final diff = await _storage.recordDinoLevel(_currentLevel, starsEarned);

    if (!mounted) return;
    final action = await HalpVictoryDialog.show(
      context,
      stars: starsEarned,
      heroEmoji: _currentDino.icon,
      title: '${_currentDino.name} Fosili Tamamlandı!',
      subtitle: diff > 0
          ? 'Tüm kemikler bulundu • $starsEarned Yıldız (+$diff ortak yıldız)!'
          : 'Tüm kemikler bulundu • $starsEarned Yıldız Kazandın!',
      infoTitle: '${_currentDino.name} Hakkında',
      infoText: _currentDino.fact,
      infoAudioClip: _currentDino.audioClip,
      showNextButton: _currentLevel < _totalLevels,
      nextButtonLabel: 'Bölüm ${_currentLevel + 1} Kaz! ▶',
    );

    if (!mounted) return;
    if (action == VictoryAction.next && _currentLevel < _totalLevels) {
      _startLevel(_currentLevel + 1);
    } else if (action == VictoryAction.replay) {
      _startLevel(_currentLevel);
    } else {
      _returnToMap();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _storage,
      builder: (context, _) {
        return Scaffold(
          body: HalpBackdrop(
            topColor: const Color(0xFFFFEFC8),
            bottomColor: const Color(0xFFFFFBF2),
            child: SafeArea(
              child: _inGame ? _buildGameView() : _buildMapView(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMapView() {
    final selectedWorld = _worlds.firstWhere(
      (w) => w.id == _selectedWorldId,
      orElse: () => _worlds.first,
    );
    final nextLvl = _nextPlayableLevel(selectedWorld);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                  child: Row(
                    children: [
                      HalpIconCircleBtn(
                        icon: Icons.arrow_back_rounded,
                        onTap: () {
                          _audio.playTap();
                          Navigator.of(context).pop();
                        },
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Dinozor Kazı',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: HalpTheme.textDark,
                          ),
                        ),
                      ),
                      HalpStarBadge(stars: _storage.starBalance),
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
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                                color: selectedWorld.accent.withValues(alpha: 0.45),
                                width: 2.5),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const HalpMascotWidget(
                                      size: 58, faceOnly: true),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Hoş geldin, ${_storage.displayName}!',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w900,
                                            color: HalpTheme.textDark,
                                          ),
                                        ),
                                        const Text(
                                          'Kumu kaz, fosil kemiklerini bul ve 12 dinozoru Halp’in sesiyle tanı!',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: HalpTheme.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: HalpToyButton(
                                      label: 'Bölüm $nextLvl Kaz!',
                                      icon: Icons.construction_rounded,
                                      color: selectedWorld.accent,
                                      height: 54,
                                      fontSize: 16,
                                      onTap: () {
                                        _audio.playTap();
                                        _startLevel(nextLvl);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  HalpToyButton(
                                    label: 'Nasıl?',
                                    icon: Icons.help_outline_rounded,
                                    color: HalpTheme.sunnyYellow,
                                    textColor: const Color(0xFF78350F),
                                    height: 54,
                                    onTap: () => HalpGuideDialog.show(
                                        context, 'dinozor'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: _worlds.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final w = entry.value;
                            final unlocked = _isWorldUnlocked(w);
                            final selected = w.id == _selectedWorldId;
                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: InkWell(
                                  onTap: () {
                                    if (!unlocked) {
                                      final prevDone = _worldCompletedCount(
                                          _worlds[idx - 1]);
                                      final left =
                                          (_worldUnlockTarget - prevDone)
                                              .clamp(1, 5);
                                      setState(() {
                                        _mapWarning =
                                            '${w.label} için önceki bölgeden $left kazı daha tamamla!';
                                      });
                                      _audio.playGentleNudge();
                                      _audio.speakClip('kilitli');
                                      return;
                                    }
                                    _audio.playTap();
                                    setState(() {
                                      _mapWarning = null;
                                      _selectedWorldId = w.id;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(18),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? w.accent
                                          : (unlocked
                                              ? Colors.white
                                              : Colors.grey.shade200),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: selected
                                            ? w.accent
                                            : HalpTheme.borderWarm,
                                        width: 2.2,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          w.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w900,
                                            color: selected
                                                ? Colors.white
                                                : HalpTheme.textDark,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          unlocked
                                              ? '★ ${_worldStarCount(w)}/60'
                                              : '🔒 ${_worldCompletedCount(_worlds[idx - 1])}/$_worldUnlockTarget',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: selected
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
                              border: Border.all(
                                  color: const Color(0xFFF59E0B), width: 2),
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
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: selectedWorld.groundBg,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                                color: selectedWorld.accent, width: 2.8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      selectedWorld.label,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: HalpTheme.textDark,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '★ ${_worldStarCount(selectedWorld)} / 60',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: selectedWorld.accent,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                selectedWorld.subtitle,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: HalpTheme.textMuted,
                                ),
                              ),
                              const SizedBox(height: 12),
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: 20,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: isWide ? 5 : 4,
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 10,
                                  childAspectRatio: isWide ? 1.25 : 1.0,
                                ),
                                itemBuilder: (context, idx) {
                                  final lvl = selectedWorld.startLevel + idx;
                                  final stars = _levelStars(lvl);
                                  final unlocked = _isLevelUnlocked(lvl);
                                  final isNext = unlocked && lvl == nextLvl;
                                  return InkWell(
                                    onTap: unlocked
                                        ? () {
                                            _audio.playTap();
                                            _startLevel(lvl);
                                          }
                                        : () {
                                            _audio.playGentleNudge();
                                            _audio.speakClip('kilitli');
                                          },
                                    borderRadius: BorderRadius.circular(18),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: isNext
                                            ? selectedWorld.accent
                                            : (unlocked
                                                ? Colors.white
                                                : Colors.white
                                                    .withValues(alpha: 0.55)),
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '$lvl',
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w900,
                                              color: isNext
                                                  ? Colors.white
                                                  : HalpTheme.textDark,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          if (unlocked)
                                            Text(
                                              '★' * stars + '☆' * (3 - stars),
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: isNext
                                                    ? const Color(0xFFFFF3C4)
                                                    : HalpTheme.sunnyOrange,
                                              ),
                                            )
                                          else
                                            Icon(Icons.lock_rounded,
                                                size: 16,
                                                color: Colors.grey.shade500),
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildGameView() {
    final world = _worldForLevel(_currentLevel);
    final foundCount = _bones.where((b) => b.found).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        children: [
          Row(
            children: [
              HalpIconCircleBtn(
                icon: Icons.map_rounded,
                iconColor: world.accent,
                tooltip: 'Haritaya Dön',
                size: 44,
                onTap: _returnToMap,
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: world.accent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Bölüm $_currentLevel • ${_currentDino.name}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: world.accent, width: 2),
                ),
                child: Text(
                  '🦴 $foundCount / ${_bones.length} Kemik',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                    color: world.accent,
                  ),
                ),
              ),
              const Spacer(),
              _soundBtn(),
            ],
          ),
          const SizedBox(height: 8),
          HalpSpeechBar(
            message: _speechText,
            mood: _halpMood,
            accentColor: world.accent,
            onGuideTap: () => HalpGuideDialog.show(context, 'dinozor'),
          ),
          const SizedBox(height: 10),
          // Geniş Tam Ekran Kazı Sahası
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final aspect = _cw / _ch;
                double w = box.maxWidth;
                double h = w / aspect;
                if (h > box.maxHeight) {
                  h = box.maxHeight;
                  w = h * aspect;
                }
                final size = Size(w, h);
                return Center(
                  child: Container(
                    width: w,
                    height: h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                          color: const Color(0xFF78350F), width: 6),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x3378350F),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: GestureDetector(
                        onPanDown: (d) =>
                            _handlePointer(d.localPosition, size, true),
                        onPanUpdate: (d) =>
                            _handlePointer(d.localPosition, size, false),
                        onPanEnd: (_) => _lastDigPoint = null,
                        child: CustomPaint(
                          size: size,
                          painter: _DinoDigPainter(
                            world: world,
                            bones: _bones,
                            holes: _holes,
                            dust: _dust,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Row(
                children: [
                  Expanded(
                    child: HalpToyButton(
                      label: 'Halp Fırça İpucu',
                      icon: Icons.brush_rounded,
                      color: HalpTheme.sunnyYellow,
                      textColor: const Color(0xFF78350F),
                      height: 48,
                      onTap: _useHint,
                    ),
                  ),
                  const SizedBox(width: 10),
                  HalpToyButton(
                    label: 'Yenile',
                    icon: Icons.refresh_rounded,
                    color: Colors.white,
                    textColor: HalpTheme.textDark,
                    height: 48,
                    onTap: () {
                      _audio.playTap();
                      _startLevel(_currentLevel);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _soundBtn() {
    return ValueListenableBuilder<bool>(
      valueListenable: _audio.soundEnabled,
      builder: (context, enabled, _) => HalpIconCircleBtn(
        icon: enabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
        iconColor: enabled ? HalpTheme.mintGreen : Colors.redAccent,
        size: 44,
        onTap: () {
          final next = _audio.toggleEnabled();
          _storage.setSoundEnabled(next);
        },
      ),
    );
  }
}

class _DinoDigPainter extends CustomPainter {
  final _DinoWorld world;
  final List<_BoneSpot> bones;
  final List<_DigHole> holes;
  final List<_DustParticle> dust;

  _DinoDigPainter({
    required this.world,
    required this.bones,
    required this.holes,
    required this.dust,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 640.0;
    final sy = size.height / 400.0;
    canvas.save();
    canvas.scale(sx, sy);

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 640, 400),
      Paint()..color = world.groundBg,
    );

    for (final bone in bones) {
      canvas.save();
      canvas.translate(bone.x, bone.y);
      canvas.rotate(bone.angle);
      if (bone.found) {
        canvas.drawCircle(
          Offset.zero,
          46,
          Paint()..color = const Color(0x55FACC15),
        );
      }
      final fillPaint = Paint()
        ..color = bone.found ? const Color(0xFFFFFDF7) : const Color(0xFFF1E7D2);
      final strokePaint = Paint()
        ..color = bone.found ? const Color(0xFFD97706) : const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2;

      final body = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-26, -8, 52, 16),
        const Radius.circular(6),
      );
      canvas.drawRRect(body, fillPaint);
      canvas.drawRRect(body, strokePaint);
      for (final knob in const [
        Offset(-26, -8),
        Offset(-26, 8),
        Offset(26, -8),
        Offset(26, 8),
      ]) {
        canvas.drawCircle(knob, 9, fillPaint);
        canvas.drawCircle(knob, 9, strokePaint);
      }
      canvas.restore();
    }

    canvas.saveLayer(const Rect.fromLTWH(0, 0, 640, 400), Paint());
    final sandPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [world.sand1, world.sand2],
      ).createShader(const Rect.fromLTWH(0, 0, 640, 400));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 640, 400), sandPaint);

    final lightDot = Paint()..color = const Color(0x22FFFFFF);
    final darkDot = Paint()..color = const Color(0x22000000);
    for (int i = 0; i < 140; i++) {
      canvas.drawCircle(
        Offset(((i * 73) % 640).toDouble(), ((i * 47) % 400).toDouble()),
        2.0 + (i % 5),
        i.isEven ? lightDot : darkDot,
      );
    }

    final clearPaint = Paint()..blendMode = BlendMode.clear;
    for (final h in holes) {
      canvas.drawCircle(h.center, h.radius, clearPaint);
    }
    canvas.restore();

    final starPaint = Paint()..color = const Color(0xFFF59E0B);
    for (final bone in bones) {
      if (!bone.found) continue;
      _drawSparkle(canvas, Offset(bone.x, bone.y - 30), 11, starPaint);
    }

    for (final p in dust) {
      canvas.drawCircle(
        Offset(p.x, p.y),
        p.radius,
        Paint()
          ..color = const Color(0xFFFEF08A)
              .withValues(alpha: p.life.clamp(0.0, 1.0)),
      );
    }

    canvas.restore();
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r * 0.32, c.dy - r * 0.32)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx + r * 0.32, c.dy + r * 0.32)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r * 0.32, c.dy + r * 0.32)
      ..lineTo(c.dx - r, c.dy)
      ..lineTo(c.dx - r * 0.32, c.dy - r * 0.32)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DinoDigPainter oldDelegate) => true;
}
