import 'package:flutter/material.dart';
import '../data/games_catalog.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/halp_theme.dart';
import '../widgets/halp_mascot.dart';
import 'facts_screen.dart';
import 'games/boyama_game_screen.dart';
import 'games/dinozor_game_screen.dart';
import 'games/hafiza_game_screen.dart';
import 'parent_corner_screen.dart';
import 'wardrobe_screen.dart';

/// 🏠 Halp Mobil — Ana Menü
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = HalpStorageService.instance;
  final _audio = HalpAudioService.instance;
  bool _greeted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_greeted && mounted) {
        _greeted = true;
        _audio.speakClip('merhaba');
      }
    });
  }

  void _openGame(String gameId) {
    _audio.stopVoice();
    _audio.playTap();
    Widget? screen;
    switch (gameId) {
      case 'dinozor':
        screen = const DinozorGameScreen();
        break;
      case 'boyama':
        screen = const BoyamaGameScreen();
        break;
      case 'hafiza':
        screen = const HafizaGameScreen();
        break;
    }
    if (screen != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => screen!),
      );
    }
  }

  Future<void> _editPlayerName() async {
    final ctrl = TextEditingController(text: _storage.playerName);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kaşif Adın Nedir?'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 18,
          decoration: const InputDecoration(
            hintText: 'Örn: Deniz, Efe, Zeynep...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    if (saved != null) {
      await _storage.setPlayerName(saved);
      _audio.playTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _storage,
      builder: (context, _) {
        final phase1 = GamesCatalog.phase1Games;
        final upcoming = GamesCatalog.upcomingGames;

        return Scaffold(
          backgroundColor: HalpTheme.bgCream,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Üst Bar: Yıldız Cüzdanı, Ses, Ebeveyn
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3C4),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: const Color(0xFFF4C45D), width: 2.2),
                        ),
                        child: Text(
                          '★ ${_storage.starBalance} Yıldız',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF8A4B00),
                          ),
                        ),
                      ),
                      const Spacer(),
                      ValueListenableBuilder<bool>(
                        valueListenable: _audio.soundEnabled,
                        builder: (context, enabled, _) => _topIconBtn(
                          enabled ? '🔊' : '🔇',
                          () {
                            final next = _audio.toggleEnabled();
                            _storage.setSoundEnabled(next);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      _topIconBtn('👨‍👩‍👧', () {
                        _audio.stopVoice();
                        _audio.playTap();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ParentCornerScreen(),
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Halp Karşılama Kahraman Kartı
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFFFFF), Color(0xFFFFF7E0)],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                          color: const Color(0xFFF4C45D), width: 2.8),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x18D97706),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _audio.speakClip('merhaba'),
                              child: const HalpMascotWidget(
                                size: 96,
                                mood: HalpMood.mutlu,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Halp ile Öğren!',
                                    style: TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.w900,
                                      color: HalpTheme.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  InkWell(
                                    onTap: _editPlayerName,
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8F6FF),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: HalpTheme.skyBlue,
                                            width: 1.6),
                                      ),
                                      child: Text(
                                        '👋 Merhaba ${_storage.displayName}! ✏️',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF0369A1),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Reklamsız • Çevrimdışı • 4–8 Yaş',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: HalpTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  _audio.stopVoice();
                                  _audio.playTap();
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const WardrobeScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: HalpTheme.sunnyOrange,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Text('👕',
                                    style: TextStyle(fontSize: 18)),
                                label: const Text('Halp’i Giydir'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  _audio.stopVoice();
                                  _audio.playTap();
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const FactsScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: HalpTheme.skyBlue,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Text('💡',
                                    style: TextStyle(fontSize: 18)),
                                label: const Text('100 Bilgi'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Günlük süre uyarısı (ebeveyn sınırı dolduysa nazik mola banner'ı)
                  if (_storage.isTimeLimitReached) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFF6366F1), width: 2.5),
                      ),
                      child: const Text(
                        '🌙 Göz Dinlendirme Molası! Bugünkü oyun süren doldu. Biraz dinlenip su içmeye ne dersin?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF312E81),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),
                  const Text(
                    '🎮 Oyunlarımız (Faz 1 — Hazır!)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: HalpTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Faz 1: 3 Büyük, Oynanabilir Oyun Kartı
                  ...phase1.map(_buildPlayableGameCard),

                  const SizedBox(height: 18),
                  const Text(
                    '🚀 Sıradaki Fazlarda Gelecek 14 Oyun',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: HalpTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: upcoming.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.2,
                    ),
                    itemBuilder: (context, idx) {
                      final g = upcoming[idx];
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: g.bgColor.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: g.themeColor.withValues(alpha: 0.35),
                              width: 1.8),
                        ),
                        child: Row(
                          children: [
                            Text(g.iconEmoji,
                                style: const TextStyle(fontSize: 26)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    g.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w900,
                                      color: HalpTheme.textDark,
                                    ),
                                  ),
                                  Text(
                                    'Yakında • ${g.badge}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: g.themeColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlayableGameCard(GameCatalogItem game) {
    String progressText = '';
    if (game.id == 'dinozor') {
      final done = _storage.dinoStars.values.where((v) => v > 0).length;
      progressText = '$done / 60 Bölüm';
    } else if (game.id == 'boyama') {
      progressText = '${_storage.boyamaCompleted.length} / 20 Sayfa';
    } else if (game.id == 'hafiza') {
      final done = _storage.hafizaStars.values.where((v) => v > 0).length;
      progressText = '$done / 60 Bölüm';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openGame(game.id),
        borderRadius: BorderRadius.circular(26),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: game.bgColor,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: game.themeColor, width: 3),
            boxShadow: [
              BoxShadow(
                color: game.themeColor.withValues(alpha: 0.2),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: game.themeColor, width: 2.5),
                ),
                child: Text(
                  game.iconEmoji,
                  style: const TextStyle(fontSize: 40),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: HalpTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      game.description,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: HalpTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            progressText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: game.themeColor,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: game.themeColor,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            'Oyna ▶',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topIconBtn(String emoji, VoidCallback onTap) {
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
        child: Text(emoji, style: const TextStyle(fontSize: 22)),
      ),
    );
  }
}
