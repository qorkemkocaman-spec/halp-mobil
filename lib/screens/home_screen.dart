import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../data/games_catalog.dart';
import '../services/audio_service.dart';
import '../services/data_loader.dart';
import '../services/storage_service.dart';
import '../theme/halp_theme.dart';
import '../widgets/halp_game_ui.dart';
import '../widgets/halp_mascot.dart';
import 'facts_screen.dart';
import 'games/boyama_game_screen.dart';
import 'games/dinozor_game_screen.dart';
import 'games/hafiza_game_screen.dart';
import 'parent_corner_screen.dart';
import 'wardrobe_screen.dart';

/// 🏠 Halp Mobil — Canlı, Resimli ve Tam Ekran Ana Menü
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = HalpStorageService.instance;
  final _audio = HalpAudioService.instance;
  final _loader = HalpDataLoader.instance;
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
          body: HalpBackdrop(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 700;
                  final maxContentW = isWide ? 1040.0 : 600.0;

                  return Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxContentW),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          isWide ? 24 : 14,
                          12,
                          isWide ? 24 : 14,
                          28,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Üst Bar
                            Row(
                              children: [
                                HalpStarBadge(
                                  stars: _storage.starBalance,
                                  showLabel: true,
                                ),
                                const Spacer(),
                                ValueListenableBuilder<bool>(
                                  valueListenable: _audio.soundEnabled,
                                  builder: (context, enabled, _) =>
                                      HalpIconCircleBtn(
                                    icon: enabled
                                        ? Icons.volume_up_rounded
                                        : Icons.volume_off_rounded,
                                    iconColor: enabled
                                        ? HalpTheme.mintGreen
                                        : Colors.redAccent,
                                    tooltip: enabled ? 'Sesi Kapat' : 'Sesi Aç',
                                    onTap: () {
                                      final next = _audio.toggleEnabled();
                                      _storage.setSoundEnabled(next);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                HalpIconCircleBtn(
                                  icon: Icons.family_restroom_rounded,
                                  iconColor: const Color(0xFF2563EB),
                                  tooltip: 'Ebeveyn Köşesi',
                                  onTap: () {
                                    _audio.stopVoice();
                                    _audio.playTap();
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const ParentCornerScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Halp Kahraman Karşılama Banner'ı
                            Container(
                              padding: EdgeInsets.all(isWide ? 20 : 16),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFFFF5D6),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: const Color(0xFFF4B942),
                                  width: 3,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x22D97706),
                                    blurRadius: 18,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: isWide
                                  ? _buildWideHero()
                                  : _buildCompactHero(),
                            ),

                            if (_storage.isTimeLimitReached) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEF2FF),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF6366F1),
                                    width: 2.5,
                                  ),
                                ),
                                child: const Text(
                                  'Göz Dinlendirme Molası! Bugünkü oyun süren doldu. Biraz dinlenip su içmeye ne dersin?',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF312E81),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 20),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Icon(Icons.sports_esports_rounded,
                                    color: HalpTheme.sunnyOrange, size: 28),
                                const Text(
                                  'Oyunlarımız',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w900,
                                    color: HalpTheme.textDark,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: HalpTheme.leafGreen,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'Faz 1 Hazır!',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Faz 1 — 3 Büyük Resimli Oyun Kartı
                            if (isWide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: phase1
                                    .map(
                                      (g) => Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 7),
                                          child: _buildVerticalGameCard(g),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              )
                            else
                              Column(
                                children: phase1
                                    .map(
                                      (g) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 14),
                                        child: _buildVerticalGameCard(g),
                                      ),
                                    )
                                    .toList(),
                              ),

                            const SizedBox(height: 22),
                            const Text(
                              'Sıradaki Fazlarda Gelecek 14 Oyun',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: HalpTheme.textMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: upcoming.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: isWide ? 4 : 2,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                childAspectRatio: isWide ? 2.1 : 2.1,
                              ),
                              itemBuilder: (context, idx) {
                                final g = upcoming[idx];
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color:
                                          g.themeColor.withValues(alpha: 0.35),
                                      width: 2,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: g.bgColor,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          g.iconEmoji,
                                          style: const TextStyle(fontSize: 22),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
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
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWideHero() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => _audio.speakClip('merhaba'),
          child: const HalpMascotWidget(size: 106, mood: HalpMood.mutlu),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Halp ile Öğren!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: HalpTheme.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _nameChip(),
                  const Text(
                    'Reklamsız • Tam Çevrimdışı • 4–8 Yaş',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: HalpTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        HalpToyButton(
          label: 'Halp’i Giydir',
          icon: Icons.checkroom_rounded,
          color: HalpTheme.sunnyOrange,
          height: 54,
          onTap: () {
            _audio.stopVoice();
            _audio.playTap();
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const WardrobeScreen()),
            );
          },
        ),
        const SizedBox(width: 10),
        HalpToyButton(
          label: '100 Bilgi',
          icon: Icons.lightbulb_rounded,
          color: HalpTheme.skyBlue,
          height: 54,
          onTap: () {
            _audio.stopVoice();
            _audio.playTap();
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const FactsScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCompactHero() {
    return Column(
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => _audio.speakClip('merhaba'),
              child: const HalpMascotWidget(size: 92, mood: HalpMood.mutlu),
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
                  const SizedBox(height: 5),
                  _nameChip(),
                  const SizedBox(height: 5),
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
              child: HalpToyButton(
                label: 'Halp’i Giydir',
                icon: Icons.checkroom_rounded,
                color: HalpTheme.sunnyOrange,
                onTap: () {
                  _audio.stopVoice();
                  _audio.playTap();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WardrobeScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: HalpToyButton(
                label: '100 Bilgi',
                icon: Icons.lightbulb_rounded,
                color: HalpTheme.skyBlue,
                onTap: () {
                  _audio.stopVoice();
                  _audio.playTap();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FactsScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _nameChip() {
    return InkWell(
      onTap: _editPlayerName,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F6FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: HalpTheme.skyBlue, width: 1.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                'Merhaba ${_storage.displayName}!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0369A1),
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.edit_rounded, size: 15, color: Color(0xFF0369A1)),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalGameCard(GameCatalogItem game) {
    final previewSvg = _loader.gamePreviews[game.id] ?? '';
    int done = 0;
    int total = 60;
    String progressLabel = '';
    if (game.id == 'dinozor') {
      done = _storage.dinoStars.values.where((v) => v > 0).length;
      total = 60;
      progressLabel = '$done / 60 Bölüm';
    } else if (game.id == 'boyama') {
      done = _storage.boyamaCompleted.length;
      total = 20;
      progressLabel = '$done / 20 Sayfa';
    } else if (game.id == 'hafiza') {
      done = _storage.hafizaStars.values.where((v) => v > 0).length;
      total = 60;
      progressLabel = '$done / 60 Bölüm';
    }

    return InkWell(
      onTap: () => _openGame(game.id),
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: game.themeColor, width: 3.2),
          boxShadow: [
            BoxShadow(
              color: game.themeColor.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Büyük Özel Vektör İllüstrasyon Önizlemesi
            Container(
              height: 156,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: game.bgColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: previewSvg.isNotEmpty
                  ? SvgPicture.string(previewSvg, fit: BoxFit.contain)
                  : Center(
                      child: Text(
                        game.iconEmoji,
                        style: const TextStyle(fontSize: 64),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          game.title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: HalpTheme.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: game.bgColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          progressLabel,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: game.themeColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    game.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: HalpTheme.textMuted,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (done / total).clamp(0.0, 1.0),
                      minHeight: 7,
                      backgroundColor: game.bgColor,
                      color: game.themeColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: HalpToyButton(
                      label: 'OYNA',
                      icon: Icons.play_arrow_rounded,
                      color: game.themeColor,
                      height: 48,
                      fontSize: 16,
                      onTap: () => _openGame(game.id),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
