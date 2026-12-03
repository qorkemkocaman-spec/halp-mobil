import 'package:flutter/material.dart';
import '../data/costumes_data.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/halp_theme.dart';
import '../widgets/halp_mascot.dart';

/// 👕 Halp'i Giydir — 6 Yuvalı Giydirme, 10 Temiz Set (60 Parça) & Yıldız Işıltısı
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  final _storage = HalpStorageService.instance;
  final _audio = HalpAudioService.instance;

  String _selectedSlotId = 'ust';
  String _selectedSetId = 'tumu';
  String? _statusMsg;

  void _showMsg(String msg) {
    setState(() => _statusMsg = msg);
  }

  Future<void> _onPartTap(CostumePart part) async {
    final unlocked = _storage.isPartUnlocked(part.id);
    if (unlocked) {
      await _storage.unlockAndEquipPart(part);
      _audio.playPlace();
      _showMsg('${part.emoji} ${part.name} giyildi!');
      return;
    }

    if (_storage.starBalance < part.price) {
      _audio.playGentleNudge();
      _audio.speakClip('kart_yetersiz');
      _showMsg('Bu parça için ${part.price} ★ gerekli! Oyun oynayıp yıldız topla!');
      return;
    }

    final ok = await _storage.unlockAndEquipPart(part);
    if (ok) {
      _audio.playUpgrade();
      _showMsg('🎉 ${part.emoji} ${part.name} açıldı ve giyildi!');
    }
  }

  Future<void> _onUpgradeEquipped() async {
    final equippedId = _storage.equipped[_selectedSlotId] ?? '';
    if (equippedId.endsWith('_klasik')) {
      _audio.playGentleNudge();
      _showMsg('Normal günlük kıyafetler parlatılmaz. Özel bir kostüm seç!');
      return;
    }
    final up = _storage.upgradeFor(equippedId);
    if (up.plus >= 7 && up.isilti >= 5) {
      _showMsg('✨ Bu parça en yüksek ★5 Yıldız Işıltısı seviyesinde!');
      return;
    }
    final cost = up.plus < 7
        ? CostumesData.normalUpgradeCosts[up.plus + 1]
        : CostumesData.isiltiUpgradeCosts[up.isilti + 1];
    if (_storage.starBalance < cost) {
      _audio.playGentleNudge();
      _audio.speakClip('kart_yetersiz');
      _showMsg('Parlatmak için $cost ★ gerekli!');
      return;
    }

    final wasIsilti = up.plus >= 7;
    final ok = await _storage.upgradePart(equippedId);
    if (ok) {
      if (wasIsilti) {
        _audio.playSparkleFanfare();
        _showMsg('✨ Yıldız Işıltısı yükseldi! Parça şimdi daha parlak ışıldıyor!');
      } else {
        _audio.playUpgrade();
        final newUp = _storage.upgradeFor(equippedId);
        _showMsg('⚡ Parça ${newUp.label} seviyesine parlatıldı!');
      }
    }
  }

  Future<void> _onEquipFullSet() async {
    if (_selectedSetId == 'tumu') return;
    if (_selectedSetId == 'klasik') {
      await _storage.resetAllToClassic();
      _audio.playTap();
      _showMsg('👦 Halp günlük normal kıyafetlerine döndü!');
      return;
    }
    final ok = await _storage.equipFullSetIfUnlocked(_selectedSetId);
    if (ok) {
      _audio.playSparkleFanfare();
      _showMsg('🏆 6/6 Tam Set giyildi! Harika görünüyorsun!');
    } else {
      final parts = CostumesData.forSet(_selectedSetId);
      int missing = 0;
      for (final p in parts) {
        if (!_storage.isPartUnlocked(p.id)) missing += p.price;
      }
      _audio.playGentleNudge();
      _audio.speakClip('kart_yetersiz');
      _showMsg('Tam seti açmak için $missing ★ yıldız gerekli!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _storage,
      builder: (context, _) {
        final fullSet = CostumesData.detectFullSet(_storage.equipped);
        final equippedId = _storage.equipped[_selectedSlotId] ?? '';
        final equippedPart = CostumesData.byId(equippedId);
        final equippedUp = _storage.upgradeFor(equippedId);
        final filteredParts =
            CostumesData.forSlot(_selectedSlotId, setFilter: _selectedSetId);

        final canUpgrade = !equippedId.endsWith('_klasik') &&
            (equippedUp.plus < 7 || equippedUp.isilti < 5);
        final nextUpgradeCost = equippedUp.plus < 7
            ? CostumesData.normalUpgradeCosts[equippedUp.plus + 1]
            : (equippedUp.isilti < 5
                ? CostumesData.isiltiUpgradeCosts[equippedUp.isilti + 1]
                : 0);

        return Scaffold(
          backgroundColor: HalpTheme.bgCream,
          body: SafeArea(
            child: Column(
              children: [
                // Üst Başlık
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          _audio.playTap();
                          Navigator.of(context).pop();
                        },
                        borderRadius: BorderRadius.circular(16),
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
                          child: const Text('⬅️', style: TextStyle(fontSize: 22)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          '👕 Halp’i Giydir',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: HalpTheme.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3C4),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: const Color(0xFFF4C45D), width: 2),
                        ),
                        child: Text(
                          '★ ${_storage.starBalance}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF8A4B00),
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Set Filtre Şeridi
                SizedBox(
                  height: 46,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: CostumesData.sets.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (context, idx) {
                      final s = CostumesData.sets[idx];
                      final sel = s.id == _selectedSetId;
                      return InkWell(
                        onTap: () {
                          _audio.playTap();
                          setState(() => _selectedSetId = s.id);
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel
                                ? const Color(0xFFFDE68A)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: sel
                                  ? const Color(0xFFF59E0B)
                                  : HalpTheme.borderWarm,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            '${s.emoji} ${s.name}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              color: sel
                                  ? const Color(0xFF78350F)
                                  : HalpTheme.textDark,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                    child: Column(
                      children: [
                        // Halp + 6 Yuva Sahnesi
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const RadialGradient(
                              colors: [Color(0xFF2B365E), Color(0xFF171D35)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                                color: const Color(0xFF475569), width: 2.5),
                          ),
                          child: Column(
                            children: [
                              if (fullSet != null)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    '🏆 6/6 Tam Set: ${fullSet.emoji} ${fullSet.name}!',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              Row(
                                children: [
                                  // Sol 3 Yuva
                                  Expanded(
                                    child: Column(
                                      children: CostumesData.slots
                                          .where((s) => s.side == 'sol')
                                          .map(_buildSlotTile)
                                          .toList(),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Orta Halp Karakteri
                                  const SizedBox(
                                    width: 145,
                                    height: 175,
                                    child: Center(
                                      child: HalpMascotWidget(
                                        size: 135,
                                        mood: HalpMood.mutlu,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Sağ 3 Yuva
                                  Expanded(
                                    child: Column(
                                      children: CostumesData.slots
                                          .where((s) => s.side == 'sag')
                                          .map(_buildSlotTile)
                                          .toList(),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              // Parlatma & Hızlı Aksiyonlar
                              Row(
                                children: [
                                  if (_selectedSetId != 'tumu')
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: _onEquipFullSet,
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: const Size(44, 46),
                                          backgroundColor:
                                              const Color(0xFFF59E0B),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8),
                                        ),
                                        child: const Text(
                                          '✨ Tam Seti Giy',
                                          style: TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    ),
                                  if (_selectedSetId != 'tumu')
                                    const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () async {
                                        await _storage.resetAllToClassic();
                                        _audio.playTap();
                                        _showMsg(
                                            '↩️ Halp günlük normal kıyafetlerine döndü!');
                                      },
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(44, 46),
                                        side: const BorderSide(
                                            color: Colors.white54, width: 1.8),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: const Text(
                                        '↩️ Normale Döndür',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Seçili Parça Parlatma (+1..+7 -> ★1..★5 Yıldız Işıltısı)
                        if (equippedPart != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: const Color(0xFFF59E0B), width: 2),
                            ),
                            child: Row(
                              children: [
                                Text(equippedPart.emoji,
                                    style: const TextStyle(fontSize: 30)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${equippedPart.name} (${equippedUp.label})',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
                                          color: HalpTheme.textDark,
                                        ),
                                      ),
                                      Text(
                                        'Parlaklık: %${equippedUp.brightnessPercent} • Güvenli yükseltme',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: HalpTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (canUpgrade)
                                  ElevatedButton(
                                    onPressed: _onUpgradeEquipped,
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(48, 46),
                                      backgroundColor: equippedUp.plus >= 7
                                          ? HalpTheme.lavender
                                          : HalpTheme.sunnyOrange,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                    ),
                                    child: Text(
                                      equippedUp.plus >= 7
                                          ? '✨ ★${equippedUp.isilti + 1} ($nextUpgradeCost★)'
                                          : '⚡ +${equippedUp.plus + 1} ($nextUpgradeCost★)',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                        if (_statusMsg != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: HalpTheme.leafGreen, width: 1.8),
                            ),
                            child: Text(
                              _statusMsg!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: Color(0xFF065F46),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 10),
                        // Seçili Yuva Parçaları Listesi
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredParts.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 1.65,
                          ),
                          itemBuilder: (context, idx) {
                            final part = filteredParts[idx];
                            final unlocked = _storage.isPartUnlocked(part.id);
                            final equipped =
                                _storage.equipped[part.slotId] == part.id;
                            final up = _storage.upgradeFor(part.id);

                            return InkWell(
                              onTap: () => _onPartTap(part),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: equipped
                                      ? const Color(0xFFFFF8E1)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: equipped
                                        ? const Color(0xFFF59E0B)
                                        : (unlocked
                                            ? HalpTheme.mintGreen
                                            : HalpTheme.borderWarm),
                                    width: equipped ? 2.8 : 2,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Text(part.emoji,
                                            style:
                                                const TextStyle(fontSize: 24)),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            part.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w900,
                                              color: HalpTheme.textDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          part.setName,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: HalpTheme.textMuted,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: equipped
                                                ? HalpTheme.leafGreen
                                                : (unlocked
                                                    ? HalpTheme.skyBlue
                                                    : const Color(0xFFFFF3C4)),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            equipped
                                                ? (up.plus > 0 || up.isilti > 0
                                                    ? '✓ ${up.label}'
                                                    : '✓ Giyili')
                                                : (unlocked
                                                    ? 'Giy'
                                                    : '★ ${part.price}'),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                              color: (equipped || unlocked)
                                                  ? Colors.white
                                                  : const Color(0xFF92400E),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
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

  Widget _buildSlotTile(CostumeSlot slot) {
    final sel = slot.id == _selectedSlotId;
    final itemId = _storage.equipped[slot.id] ?? slot.classicId;
    final part = CostumesData.byId(itemId);
    final up = _storage.upgradeFor(itemId);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () {
          _audio.playTap();
          setState(() => _selectedSlotId = slot.id);
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: sel
                ? const Color(0xFF334155)
                : const Color(0xFF1E293B).withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: sel
                  ? const Color(0xFFFACC15)
                  : (up.isilti > 0
                      ? const Color(0xFFA855F7)
                      : const Color(0xFF475569)),
              width: sel ? 2.5 : 1.8,
            ),
          ),
          child: Column(
            children: [
              Text(
                part?.emoji ?? slot.emoji,
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 2),
              Text(
                slot.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (up.plus > 0 || up.isilti > 0)
                Text(
                  up.label,
                  style: const TextStyle(
                    color: Color(0xFFFDE047),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
