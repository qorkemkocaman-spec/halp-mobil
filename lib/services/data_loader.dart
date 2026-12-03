import 'dart:convert';
import 'package:flutter/services.dart';

class HalpFact {
  final String id;
  final String category;
  final String title;
  final String text;
  final String audioClip;

  const HalpFact({
    required this.id,
    required this.category,
    required this.title,
    required this.text,
    required this.audioClip,
  });

  factory HalpFact.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    return HalpFact(
      id: id,
      category: j['kategori'] as String? ?? 'hayvanlar',
      title: j['baslik'] as String? ?? '',
      text: j['metin'] as String? ?? '',
      audioClip: 'bilgi_$id',
    );
  }
}

class HalpCard {
  final String id;
  final String series;
  final bool hasAudio;
  final String name;
  final String subtitle;
  final int price;
  final String story;
  final String svg;

  const HalpCard({
    required this.id,
    required this.series,
    required this.hasAudio,
    required this.name,
    required this.subtitle,
    required this.price,
    required this.story,
    required this.svg,
  });

  String get audioClip => 'kart_$id';

  factory HalpCard.fromJson(Map<String, dynamic> j) => HalpCard(
        id: j['id'] as String,
        series: j['seri'] as String? ?? 'mitoloji',
        hasAudio: j['sesli'] == true,
        name: j['ad'] as String? ?? '',
        subtitle: j['altBaslik'] as String? ?? '',
        price: (j['fiyat'] as num?)?.toInt() ?? 5,
        story: j['hikaye'] as String? ?? '',
        svg: j['svg'] as String? ?? '',
      );
}

class BoyamaTemplate {
  final String id;
  final String name;
  final String icon;
  final bool detailed;
  final String svg;

  const BoyamaTemplate({
    required this.id,
    required this.name,
    required this.icon,
    required this.detailed,
    required this.svg,
  });

  factory BoyamaTemplate.fromJson(Map<String, dynamic> j) => BoyamaTemplate(
        id: j['id'] as String,
        name: j['ad'] as String? ?? '',
        icon: j['ikon'] as String? ?? '🎨',
        detailed: j['detayli'] == true,
        svg: j['svg'] as String? ?? '',
      );
}

/// Çevrimdışı JSON varlık yükleyici (100 bilgi, 36 kart, 30 hafıza SVG, 20 boyama şablonu)
class HalpDataLoader {
  HalpDataLoader._internal();
  static final HalpDataLoader instance = HalpDataLoader._internal();

  List<HalpFact> facts = const [];
  List<HalpCard> cards = const [];
  Map<String, String> hafizaSvgs = const {};
  List<BoyamaTemplate> boyamaTemplates = const [];
  Map<String, String> gamePreviews = const {};

  bool _loaded = false;

  Future<void> loadAll() async {
    if (_loaded) return;
    final results = await Future.wait([
      rootBundle.loadString('assets/data/facts.json'),
      rootBundle.loadString('assets/data/cards.json'),
      rootBundle.loadString('assets/data/hafiza_svgs.json'),
      rootBundle.loadString('assets/data/boyama_templates.json'),
      rootBundle.loadString('assets/data/game_previews.json'),
    ]);

    final factsList = jsonDecode(results[0]) as List;
    facts = factsList
        .map((e) => HalpFact.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    final cardsList = jsonDecode(results[1]) as List;
    cards = cardsList
        .map((e) => HalpCard.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    final svgsMap = jsonDecode(results[2]) as Map;
    hafizaSvgs = svgsMap.map((k, v) => MapEntry(k.toString(), v.toString()));

    final boyamaList = jsonDecode(results[3]) as List;
    boyamaTemplates = boyamaList
        .map((e) => BoyamaTemplate.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    final previewsMap = jsonDecode(results[4]) as Map;
    gamePreviews =
        previewsMap.map((k, v) => MapEntry(k.toString(), v.toString()));

    _loaded = true;
  }

  HalpFact? factById(String id) {
    for (final f in facts) {
      if (f.id == id) return f;
    }
    return null;
  }

  List<HalpCard> get mitolojiCards =>
      cards.where((c) => c.series == 'mitoloji').toList();
}
