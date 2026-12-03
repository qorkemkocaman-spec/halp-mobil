import 'package:flutter/material.dart';

/// Halp — 17 Oyunluk Tek Veri Kaynağı Kataloğu (`ortak/oyunlar.js` uyumlu)
/// Faz 1'de ilk 3 oyun tam oynanabilir; kalan 14 oyun sonraki fazlarda açılır.
class GameCatalogItem {
  final String id;
  final String title;
  final String description;
  final String badge;
  final String iconEmoji;
  final Color themeColor;
  final Color bgColor;
  final bool playableInPhase1;

  const GameCatalogItem({
    required this.id,
    required this.title,
    required this.description,
    required this.badge,
    required this.iconEmoji,
    required this.themeColor,
    required this.bgColor,
    required this.playableInPhase1,
  });
}

class GamesCatalog {
  static const List<GameCatalogItem> all = [
    // ===== FAZ 1: TAM OYNANABİLİR İLK 3 OYUN =====
    GameCatalogItem(
      id: 'dinozor',
      title: 'Dinozor Kazı',
      description: '60 bölümlü fosil kazı macerası! Kumu kaz, 12 dinozoru sesli dinle.',
      badge: '60 Bölüm • 12 Dinozor',
      iconEmoji: '🦕',
      themeColor: Color(0xFFD97706),
      bgColor: Color(0xFFFEF3C7),
      playableInPhase1: true,
    ),
    GameCatalogItem(
      id: 'boyama',
      title: 'Boyama ve Çizim Defteri',
      description: '20 renkli şablon, serbest çizim, yansımalı ayna ve çıkartmalar!',
      badge: '20 Sayfa • Ayna Çizim',
      iconEmoji: '🎨',
      themeColor: Color(0xFFFF5C93),
      bgColor: Color(0xFFFFEDF4),
      playableInPhase1: true,
    ),
    GameCatalogItem(
      id: 'hafiza',
      title: 'Hafıza ve Bilgi',
      description: '60 bölümlü kart eşleştirme! Her eşleşmede Halp sesli bilgi anlatır.',
      badge: '60 Bölüm • 4 Tema',
      iconEmoji: '🧠',
      themeColor: Color(0xFF7B61FF),
      bgColor: Color(0xFFF1ECFF),
      playableInPhase1: true,
    ),
    // ===== SONRAKİ FAZLARDA EKLENECEK 14 OYUN =====
    GameCatalogItem(
      id: 'sudoku',
      title: 'Çocuk Sudokusu',
      description: '60 bölümlü resimli sudoku bulmacaları (4×4, 6×6, 9×9).',
      badge: 'Faz 2',
      iconEmoji: '🧩',
      themeColor: Color(0xFF2EC4B6),
      bgColor: Color(0xFFE5FAF7),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'matematik',
      title: 'Matematik ve Örüntü',
      description: 'Görsel sayma, örüntü tamamlama, toplama ve çıkarma.',
      badge: 'Faz 2',
      iconEmoji: '🔢',
      themeColor: Color(0xFFFF7B54),
      bgColor: Color(0xFFFFF1EB),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'okuma',
      title: 'Hece ve Harf Bahçesi',
      description: '120 bölüm, 72 sesli kelime: hece sayma, ilk ses ve tren.',
      badge: 'Faz 2',
      iconEmoji: '🚂',
      themeColor: Color(0xFF20A4F3),
      bgColor: Color(0xFFE8F6FF),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'kodlama',
      title: 'Kodlama Labirenti',
      description: 'Okları diz, anahtarı al, ışınlanma kapısından geç!',
      badge: 'Faz 2',
      iconEmoji: '🧭',
      themeColor: Color(0xFF19B87A),
      bgColor: Color(0xFFE7FAF1),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'atolye',
      title: 'Renk ve Şekil Atölyesi',
      description: 'Gölge eşleştirme, renk karıştırma ve geometrik parçalar.',
      badge: 'Faz 2',
      iconEmoji: '🦋',
      themeColor: Color(0xFFE85D9E),
      bgColor: Color(0xFFFFEEF7),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'saat',
      title: 'Saat ve Zaman Kaşifi',
      description: 'Akrep ve yelkovanla tam, buçuk ve çeyrek saatleri öğren.',
      badge: 'Faz 3',
      iconEmoji: '⏰',
      themeColor: Color(0xFF4F6DF5),
      bgColor: Color(0xFFEEF2FF),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'muzik',
      title: 'Müzik ve Ritim Bahçesi',
      description: 'Renkli ksilofon notaları ve enstrüman tanıma.',
      badge: 'Faz 3',
      iconEmoji: '🎹',
      themeColor: Color(0xFFF59E0B),
      bgColor: Color(0xFFFFFBEB),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'doga',
      title: 'Doğa ve Bilim Kaşifi',
      description: 'Yaşam alanları, mevsimler ve geri dönüşüm kahramanlığı.',
      badge: 'Faz 3',
      iconEmoji: '🌿',
      themeColor: Color(0xFF22A559),
      bgColor: Color(0xFFECFDF5),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'macera',
      title: 'Halp’in Macerası',
      description: '60 bölümlü koş, zıpla, ? kutularından bilgi kazan!',
      badge: 'Faz 3',
      iconEmoji: '🏃',
      themeColor: Color(0xFFE63946),
      bgColor: Color(0xFFFFEEF0),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'yapboz',
      title: 'Yapboz Bahçesi',
      description: '2×2, 3×2 ve 4×3 renkli çocuk yapbozları.',
      badge: 'Faz 3',
      iconEmoji: '🖼️',
      themeColor: Color(0xFF8B5CF6),
      bgColor: Color(0xFFF3EEFF),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'uzay',
      title: 'Uzay Macerası',
      description: '8 gezegeni keşfet, göktaşlarından kaç ve uzay bilgisi kap!',
      badge: 'Faz 4',
      iconEmoji: '🚀',
      themeColor: Color(0xFF3B49DF),
      bgColor: Color(0xFFEDF0FF),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'ingilizce',
      title: 'İlk İngilizce Kelimeler',
      description: '24 gerçek Halp İngilizce telaffuzuyla renkler ve hayvanlar.',
      badge: 'Faz 4',
      iconEmoji: '🌍',
      themeColor: Color(0xFF0EA5E9),
      bgColor: Color(0xFFE0F2FE),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'ikikisilik',
      title: '2 Kişilik Yarış',
      description: 'Aynı ekranda kardeşinle veya ailenle dostça yarış!',
      badge: 'Faz 4',
      iconEmoji: '🏆',
      themeColor: Color(0xFFF97316),
      bgColor: Color(0xFFFFF7ED),
      playableInPhase1: false,
    ),
    GameCatalogItem(
      id: 'trafik',
      title: 'Trafik & Güvenli Şehir',
      description: 'Kırmızıda dur, yeşilde git, yayalara yol ver!',
      badge: 'Faz 4',
      iconEmoji: '🚦',
      themeColor: Color(0xFF16A34A),
      bgColor: Color(0xFFDCFCE7),
      playableInPhase1: false,
    ),
  ];

  static List<GameCatalogItem> get phase1Games =>
      all.where((g) => g.playableInPhase1).toList();

  static List<GameCatalogItem> get upcomingGames =>
      all.where((g) => !g.playableInPhase1).toList();
}
