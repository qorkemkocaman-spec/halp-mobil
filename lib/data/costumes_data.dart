// Halp — 6 Yuvalı Giydirme, 10 Temiz Tam Set (60 Parça) & Yıldız Işıltısı
// `cocuk-oyun` v56 temizlenmiş sürümü esas alınmıştır:
// - Gümüş Muhafız (altın yıldız armalı)
// - Gökbilimci (ay-yıldızlı başlık + hilal ışık asası)
// - Kaptan (deniz kaptanı)
// - Kesici silah veya yasaklı sembol yoktur.
// - "Rebirth" yerine "Yıldız Işıltısı" kullanılır.

class CostumeSlot {
  final String id;
  final String name;
  final String emoji;
  final String side; // 'sol' or 'sag'
  final String classicId;

  const CostumeSlot({
    required this.id,
    required this.name,
    required this.emoji,
    required this.side,
    required this.classicId,
  });
}

class CostumeSet {
  final String id;
  final String name;
  final String emoji;

  const CostumeSet({
    required this.id,
    required this.name,
    required this.emoji,
  });
}

class CostumePart {
  final String id;
  final String slotId;
  final String setId;
  final String setName;
  final String name;
  final String emoji;
  final int price;
  final String description;

  const CostumePart({
    required this.id,
    required this.slotId,
    required this.setId,
    required this.setName,
    required this.name,
    required this.emoji,
    required this.price,
    required this.description,
  });
}

class UpgradeLevel {
  final int plus; // 0..7
  final int isilti; // 0..5 (Yıldız Işıltısı)

  const UpgradeLevel({this.plus = 0, this.isilti = 0});

  String get label {
    if (isilti > 0) return '★$isilti Işıltı';
    if (plus > 0) return '+$plus';
    return '+0';
  }

  int get brightnessPercent => (((plus + isilti) / 12.0) * 100).round();

  Map<String, dynamic> toJson() => {'plus': plus, 'isilti': isilti};

  factory UpgradeLevel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UpgradeLevel();
    final p = (json['plus'] as num?)?.toInt() ?? 0;
    final i = (json['isilti'] as num?)?.toInt() ?? 0;
    return UpgradeLevel(
      plus: p.clamp(0, 7),
      isilti: i.clamp(0, 5),
    );
  }
}

class CostumesData {
  static const List<int> normalUpgradeCosts = [0, 2, 3, 4, 5, 6, 8, 10];
  static const List<int> isiltiUpgradeCosts = [0, 12, 16, 22, 28, 36];

  static const List<CostumeSlot> slots = [
    CostumeSlot(id: 'baslik', name: 'Başlık', emoji: '👑', side: 'sol', classicId: 'baslik_klasik'),
    CostumeSlot(id: 'ust', name: 'Üst', emoji: '👕', side: 'sol', classicId: 'ust_klasik'),
    CostumeSlot(id: 'pantolon', name: 'Pantolon', emoji: '👖', side: 'sol', classicId: 'pantolon_klasik'),
    CostumeSlot(id: 'kolluk', name: 'Kolluk', emoji: '🧤', side: 'sag', classicId: 'kolluk_klasik'),
    CostumeSlot(id: 'ayakkabi', name: 'Ayakkabı', emoji: '👟', side: 'sag', classicId: 'ayakkabi_klasik'),
    CostumeSlot(id: 'aksesuar', name: 'El Aksesuarı', emoji: '⭐', side: 'sag', classicId: 'aksesuar_klasik'),
  ];

  static const List<CostumeSet> sets = [
    CostumeSet(id: 'tumu', name: 'Tümü', emoji: '🌟'),
    CostumeSet(id: 'millitakim', name: 'Milli Takım', emoji: '🇹🇷'),
    CostumeSet(id: 'astronot', name: 'Astronot', emoji: '🚀'),
    CostumeSet(id: 'muhafiz', name: 'Muhafız', emoji: '🛡️'),
    CostumeSet(id: 'savasci', name: 'Savaşçı', emoji: '🦁'),
    CostumeSet(id: 'gokbilimci', name: 'Gökbilimci', emoji: '🔭'),
    CostumeSet(id: 'kaptan', name: 'Kaptan', emoji: '⚓'),
    CostumeSet(id: 'kasif', name: 'Kaşif', emoji: '🧭'),
    CostumeSet(id: 'kahraman', name: 'Kahraman', emoji: '🦸'),
    CostumeSet(id: 'ejder', name: 'Ejder', emoji: '🐉'),
    CostumeSet(id: 'klasik', name: 'Normal', emoji: '👦'),
  ];

  static const Map<String, String> defaultEquipped = {
    'baslik': 'baslik_klasik',
    'ust': 'ust_klasik',
    'pantolon': 'pantolon_klasik',
    'kolluk': 'kolluk_klasik',
    'ayakkabi': 'ayakkabi_klasik',
    'aksesuar': 'aksesuar_klasik',
  };

  static const List<CostumePart> parts = [
    // ---- BAŞLIK (10) ----
    CostumePart(id: 'baslik_klasik', slotId: 'baslik', setId: 'klasik', setName: 'Normal', name: 'Normal Saç', emoji: '👦', price: 0, description: 'Halp’in sevilen altın saçlı normal görünümü.'),
    CostumePart(id: 'baslik_kasif', slotId: 'baslik', setId: 'kasif', setName: 'Kaşif', name: 'Kaşif Şapkası', emoji: '👒', price: 4, description: 'Orman ve dağ keşifleri için macera şapkası!'),
    CostumePart(id: 'baslik_millitakim', slotId: 'baslik', setId: 'millitakim', setName: 'Milli Takım', name: 'Ay-Yıldızlı Bandana', emoji: '🇹🇷', price: 8, description: 'Kırmızı-beyaz Ay-Yıldızlı şampiyon saç bandı!'),
    CostumePart(id: 'baslik_kaptan', slotId: 'baslik', setId: 'kaptan', setName: 'Kaptan', name: 'Kaptan Şapkası', emoji: '⚓', price: 10, description: 'Altın yıldızlı deniz kaptanı şapkası!'),
    CostumePart(id: 'baslik_astronot', slotId: 'baslik', setId: 'astronot', setName: 'Astronot', name: 'Astronot Kaskı', emoji: '👨‍🚀', price: 12, description: 'Parlak camlı ve antenli uzay kaşifi kaskı!'),
    CostumePart(id: 'baslik_gokbilimci', slotId: 'baslik', setId: 'gokbilimci', setName: 'Gökbilimci', name: 'Yıldız Bilgini Şapkası', emoji: '🔭', price: 16, description: 'Gece mavisi, altın ay-yıldızlı gökbilimci başlığı!'),
    CostumePart(id: 'baslik_muhafiz', slotId: 'baslik', setId: 'muhafiz', setName: 'Muhafız', name: 'Gümüş Muhafız Miğferi', emoji: '🛡️', price: 20, description: 'Mavi sorguçlu parlak çelik muhafız miğferi!'),
    CostumePart(id: 'baslik_savasci', slotId: 'baslik', setId: 'savasci', setName: 'Savaşçı', name: 'Altın Aslan Miğferi', emoji: '🦁', price: 26, description: 'Altın kanatlı, kızıl taşlı savaşçı miğferi!'),
    CostumePart(id: 'baslik_kahraman', slotId: 'baslik', setId: 'kahraman', setName: 'Kahraman', name: 'Kahraman Alın Bandı', emoji: '🦸', price: 32, description: 'Altın yıldızlı süper kahraman alın bandı!'),
    CostumePart(id: 'baslik_ejder', slotId: 'baslik', setId: 'ejder', setName: 'Ejder', name: 'Altın Ejder Tacı', emoji: '👑', price: 42, description: 'Renkli taşlarla ışıldayan efsane ejder tacı!'),

    // ---- ÜST (10) ----
    CostumePart(id: 'ust_klasik', slotId: 'ust', setId: 'klasik', setName: 'Normal', name: 'Günlük Kapüşonlu', emoji: '🧥', price: 0, description: 'Halp’in rahat günlük kapüşonlu montu.'),
    CostumePart(id: 'ust_kasif', slotId: 'ust', setId: 'kasif', setName: 'Kaşif', name: 'Kaşif Yeleği', emoji: '🦺', price: 5, description: 'Doğa rozetli yemyeşil orman kaşifi yeleği!'),
    CostumePart(id: 'ust_millitakim', slotId: 'ust', setId: 'millitakim', setName: 'Milli Takım', name: 'Türk Milli Forma', emoji: '🇹🇷', price: 10, description: 'Göğsünde Ay-Yıldız taşıyan kırmızı-beyaz milli forma!'),
    CostumePart(id: 'ust_kaptan', slotId: 'ust', setId: 'kaptan', setName: 'Kaptan', name: 'Kaptan Ceketi', emoji: '⚓', price: 12, description: 'Altın omuzluklu lacivert deniz kaptanı ceketi!'),
    CostumePart(id: 'ust_uzay', slotId: 'ust', setId: 'astronot', setName: 'Astronot', name: 'Astronot Giysisi', emoji: '🚀', price: 14, description: 'Göğsünde ışıklı kontrol paneli olan uzay giysisi!'),
    CostumePart(id: 'ust_gokbilimci', slotId: 'ust', setId: 'gokbilimci', setName: 'Gökbilimci', name: 'Gökbilimci Cübbesi', emoji: '🌟', price: 18, description: 'Parlak kumaştan yıldızlı gökbilimci cübbesi!'),
    CostumePart(id: 'ust_muhafiz', slotId: 'ust', setId: 'muhafiz', setName: 'Muhafız', name: 'Gümüş Plaka Zırh', emoji: '🛡️', price: 24, description: 'Mavi pelerinli ve yıldız armalı parlak çelik zırh!'),
    CostumePart(id: 'ust_savasci', slotId: 'ust', setId: 'savasci', setName: 'Savaşçı', name: 'Altın Savaşçı Zırhı', emoji: '🦁', price: 30, description: 'Altın omuzluklu ve kızıl pelerinli ağır savaşçı zırhı!'),
    CostumePart(id: 'ust_kahraman', slotId: 'ust', setId: 'kahraman', setName: 'Kahraman', name: 'Süper Pelerin', emoji: '🦸', price: 36, description: 'Kırmızı pelerinli ve altın yıldızlı kahraman üstü!'),
    CostumePart(id: 'ust_ejder', slotId: 'ust', setId: 'ejder', setName: 'Ejder', name: 'Kanatlı Ejder Zırhı', emoji: '🐉', price: 48, description: 'Mor ejder kanatlı ve altın nişanlı efsane zırh!'),

    // ---- PANTOLON (10) ----
    CostumePart(id: 'pantolon_klasik', slotId: 'pantolon', setId: 'klasik', setName: 'Normal', name: 'Günlük Pantolon', emoji: '👖', price: 0, description: 'Halp’in rahat günlük pantolonu.'),
    CostumePart(id: 'pantolon_kasif', slotId: 'pantolon', setId: 'kasif', setName: 'Kaşif', name: 'Kaşif Kargo', emoji: '🏕️', price: 4, description: 'Çok cepli macera ve doğa yürüyüşü pantolonu!'),
    CostumePart(id: 'pantolon_millitakim', slotId: 'pantolon', setId: 'millitakim', setName: 'Milli Takım', name: 'Milli Takım Şortu', emoji: '⚽', price: 8, description: 'Kırmızı şeritli beyaz milli takım şortu!'),
    CostumePart(id: 'pantolon_kaptan', slotId: 'pantolon', setId: 'kaptan', setName: 'Kaptan', name: 'Denizci Pantolonu', emoji: '⚓', price: 10, description: 'Altın kemerli lacivert denizci pantolonu!'),
    CostumePart(id: 'pantolon_uzay', slotId: 'pantolon', setId: 'astronot', setName: 'Astronot', name: 'Astronot Tulum Altı', emoji: '🛸', price: 12, description: 'Hafif ve parlak gümüş uzay yürüyüşü pantolonu!'),
    CostumePart(id: 'pantolon_gokbilimci', slotId: 'pantolon', setId: 'gokbilimci', setName: 'Gökbilimci', name: 'Yıldızlı Kumaş Altı', emoji: '✨', price: 15, description: 'Lacivert parıltılı rahat gökbilimci pantolonu!'),
    CostumePart(id: 'pantolon_muhafiz', slotId: 'pantolon', setId: 'muhafiz', setName: 'Muhafız', name: 'Çelik Zırh Pantolonu', emoji: '🛡️', price: 19, description: 'Parlak gümüş dizlikli muhafız zırh altı!'),
    CostumePart(id: 'pantolon_savasci', slotId: 'pantolon', setId: 'savasci', setName: 'Savaşçı', name: 'Savaşçı Zırh Altı', emoji: '🦁', price: 24, description: 'Altın şeritli kızıl savaşçı zırh pantolonu!'),
    CostumePart(id: 'pantolon_kahraman', slotId: 'pantolon', setId: 'kahraman', setName: 'Kahraman', name: 'Kahraman Altı', emoji: '⚡', price: 28, description: 'Hızlı koşu için mavi-altın süper pantolon!'),
    CostumePart(id: 'pantolon_ejder', slotId: 'pantolon', setId: 'ejder', setName: 'Ejder', name: 'Ejder Zırh Altı', emoji: '🐉', price: 38, description: 'Mor-altın işlemeli efsane ejder zırh pantolonu!'),

    // ---- KOLLUK (10) ----
    CostumePart(id: 'kolluk_klasik', slotId: 'kolluk', setId: 'klasik', setName: 'Normal', name: 'Günlük Bileklik', emoji: '✋', price: 0, description: 'Halp’in normal sade bilekliği.'),
    CostumePart(id: 'kolluk_kasif', slotId: 'kolluk', setId: 'kasif', setName: 'Kaşif', name: 'Kaşif Eldiveni', emoji: '🧤', price: 4, description: 'Tırmanış ve keşifler için yeşil eldiven!'),
    CostumePart(id: 'kolluk_millitakim', slotId: 'kolluk', setId: 'millitakim', setName: 'Milli Takım', name: 'Kırmızı Bileklik', emoji: '🇹🇷', price: 7, description: 'Milli takım renklerinde sporcu bilekliği!'),
    CostumePart(id: 'kolluk_kaptan', slotId: 'kolluk', setId: 'kaptan', setName: 'Kaptan', name: 'Altın Manşet Kolluk', emoji: '⚓', price: 9, description: 'Altın şeritli kaptan bilekliği!'),
    CostumePart(id: 'kolluk_uzay', slotId: 'kolluk', setId: 'astronot', setName: 'Astronot', name: 'Astronot Eldiveni', emoji: '🛰️', price: 11, description: 'Turkuaz ışıklı uzay mekiği eldiveni!'),
    CostumePart(id: 'kolluk_gokbilimci', slotId: 'kolluk', setId: 'gokbilimci', setName: 'Gökbilimci', name: 'Yıldızlı Kolluk', emoji: '🌟', price: 14, description: 'Altın yıldızlı yumuşak gökbilimci eldiveni!'),
    CostumePart(id: 'kolluk_muhafiz', slotId: 'kolluk', setId: 'muhafiz', setName: 'Muhafız', name: 'Gümüş Zırh Kolluğu', emoji: '🛡️', price: 18, description: 'Parlak çelik plaka muhafız eldiveni!'),
    CostumePart(id: 'kolluk_savasci', slotId: 'kolluk', setId: 'savasci', setName: 'Savaşçı', name: 'Altın Pençe Kolluğu', emoji: '🦁', price: 22, description: 'Altın kaplama güçlü savaşçı eldiveni!'),
    CostumePart(id: 'kolluk_kahraman', slotId: 'kolluk', setId: 'kahraman', setName: 'Kahraman', name: 'Süper Güç Eldiveni', emoji: '💪', price: 26, description: 'Altın bileklikli kırmızı kahraman eldiveni!'),
    CostumePart(id: 'kolluk_ejder', slotId: 'kolluk', setId: 'ejder', setName: 'Ejder', name: 'Ejder Kolluğu', emoji: '🔥', price: 35, description: 'Altın ve mor ışıldayan efsane ejder eldiveni!'),

    // ---- AYAKKABI (10) ----
    CostumePart(id: 'ayakkabi_klasik', slotId: 'ayakkabi', setId: 'klasik', setName: 'Normal', name: 'Günlük Spor Ayakkabı', emoji: '👟', price: 0, description: 'Halp’in rahat günlük kırmızı spor ayakkabısı.'),
    CostumePart(id: 'ayakkabi_kasif', slotId: 'ayakkabi', setId: 'kasif', setName: 'Kaşif', name: 'Doğa Botu', emoji: '🥾', price: 4, description: 'Orman ve dağ patikaları için sağlam bot!'),
    CostumePart(id: 'ayakkabi_millitakim', slotId: 'ayakkabi', setId: 'millitakim', setName: 'Milli Takım', name: 'Milli Krampon', emoji: '⚽', price: 8, description: 'Hızlı goller için kırmızı-beyaz krampon!'),
    CostumePart(id: 'ayakkabi_kaptan', slotId: 'ayakkabi', setId: 'kaptan', setName: 'Kaptan', name: 'Kaptan Çizmesi', emoji: '⚓', price: 10, description: 'Altın tokalı dayanıklı kaptan çizmesi!'),
    CostumePart(id: 'ayakkabi_uzay', slotId: 'ayakkabi', setId: 'astronot', setName: 'Astronot', name: 'Ay Yürüyüş Botu', emoji: '🚀', price: 12, description: 'Ayda zıplamayı sağlayan turkuaz uzay botu!'),
    CostumePart(id: 'ayakkabi_gokbilimci', slotId: 'ayakkabi', setId: 'gokbilimci', setName: 'Gökbilimci', name: 'Gökbilimci Botu', emoji: '✨', price: 15, description: 'Altın tabanlı gece mavisi yıldızlı çizme!'),
    CostumePart(id: 'ayakkabi_muhafiz', slotId: 'ayakkabi', setId: 'muhafiz', setName: 'Muhafız', name: 'Demir Zırh Botu', emoji: '🛡️', price: 19, description: 'Parlak gümüş muhafız zırh çizmesi!'),
    CostumePart(id: 'ayakkabi_savasci', slotId: 'ayakkabi', setId: 'savasci', setName: 'Savaşçı', name: 'Altın Savaşçı Botu', emoji: '🦁', price: 24, description: 'Altın zırhlı güçlü savaşçı çizmesi!'),
    CostumePart(id: 'ayakkabi_kahraman', slotId: 'ayakkabi', setId: 'kahraman', setName: 'Kahraman', name: 'Turbo Çizme', emoji: '⚡', price: 28, description: 'Şimşek hızında koşan kahraman çizmesi!'),
    CostumePart(id: 'ayakkabi_ejder', slotId: 'ayakkabi', setId: 'ejder', setName: 'Ejder', name: 'Kanatlı Ejder Botu', emoji: '🪽', price: 38, description: 'Altın kanatlı efsane ejder zırh botu!'),

    // ---- EL AKSESUARI (10 — Çocuk dostu, kesici silah yok!) ----
    CostumePart(id: 'aksesuar_klasik', slotId: 'aksesuar', setId: 'klasik', setName: 'Normal', name: 'Aksesuarsız (Normal)', emoji: '✋', price: 0, description: 'Halp’in normal eli — aksesuar taşımaz.'),
    CostumePart(id: 'aksesuar_buyutec', slotId: 'aksesuar', setId: 'kasif', setName: 'Kaşif', name: 'Altın Büyüteç', emoji: '🔍', price: 5, description: 'Doğa ve bilim sırlarını inceleyen altın büyüteç!'),
    CostumePart(id: 'aksesuar_millitakim', slotId: 'aksesuar', setId: 'millitakim', setName: 'Milli Takım', name: 'Şampiyonluk Topu', emoji: '⚽', price: 9, description: 'Kırmızı-beyaz yıldızlı şampiyonluk futbol topu!'),
    CostumePart(id: 'aksesuar_kaptan', slotId: 'aksesuar', setId: 'kaptan', setName: 'Kaptan', name: 'Altın Dürbün', emoji: '🔭', price: 11, description: 'Uzak adaları gören pirinç kaptan dürbünü!'),
    CostumePart(id: 'aksesuar_fener', slotId: 'aksesuar', setId: 'astronot', setName: 'Astronot', name: 'Yıldız Feneri', emoji: '🔦', price: 14, description: 'Karanlık uzay yollarını aydınlatan ışıklı fener!'),
    CostumePart(id: 'aksesuar_gokbilimci', slotId: 'aksesuar', setId: 'gokbilimci', setName: 'Gökbilimci', name: 'Hilal Işık Asası', emoji: '🌙', price: 18, description: 'Hilal kristalli parlayan gökbilimci asası!'),
    CostumePart(id: 'aksesuar_muhafiz', slotId: 'aksesuar', setId: 'muhafiz', setName: 'Muhafız', name: 'Güneş Kalkanı', emoji: '🛡️', price: 22, description: 'Altın yıldızlı, dostları koruyan muhafız kalkanı!'),
    CostumePart(id: 'aksesuar_savasci', slotId: 'aksesuar', setId: 'savasci', setName: 'Savaşçı', name: 'Şimşek Sancağı', emoji: '⚡', price: 28, description: 'Altın şimşekli cesaret sancağı!'),
    CostumePart(id: 'aksesuar_ruzgargulu', slotId: 'aksesuar', setId: 'kahraman', setName: 'Kahraman', name: 'Gökkuşağı Rüzgar Gülü', emoji: '🌀', price: 32, description: 'Döndükçe renk saçan neşeli rüzgar gülü!'),
    CostumePart(id: 'aksesuar_asa', slotId: 'aksesuar', setId: 'ejder', setName: 'Ejder', name: 'Efsane Yıldız Asası', emoji: '🌟', price: 44, description: 'Altın yıldızlı, ışıl ışıl efsane ejder asası!'),
  ];

  static CostumePart? byId(String id) {
    for (final p in parts) {
      if (p.id == id) return p;
    }
    return null;
  }

  static List<CostumePart> forSlot(String slotId, {String setFilter = 'tumu'}) {
    return parts.where((p) {
      if (p.slotId != slotId) return false;
      if (setFilter != 'tumu' && p.setId != setFilter) return false;
      return true;
    }).toList();
  }

  static List<CostumePart> forSet(String setId) {
    return parts.where((p) => p.setId == setId).toList();
  }

  static CostumeSet? detectFullSet(Map<String, String> equipped) {
    final setIds = slots.map((s) {
      final part = byId(equipped[s.id] ?? s.classicId);
      return part?.setId ?? 'klasik';
    }).toList();
    final first = setIds.first;
    if (first != 'klasik' && setIds.every((id) => id == first)) {
      for (final s in sets) {
        if (s.id == first) return s;
      }
    }
    return null;
  }
}
