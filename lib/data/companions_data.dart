import 'package:flutter/material.dart';

/// Halp — 6 Sevimli Yoldaş (Pet) Kataloğu (`ortak/yoldas.js` dosyasından taşındı)
class CompanionItem {
  final String id;
  final String name;
  final String subtitle;
  final String emoji;
  final int price;
  final Color color;

  const CompanionItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.emoji,
    required this.price,
    required this.color,
  });
}

class CompanionsData {
  static const List<int> levelCosts = [0, 0, 12, 20, 30, 45];

  static const List<CompanionItem> all = [
    CompanionItem(
      id: 'kedi',
      name: 'Pamuk Kedi',
      subtitle: 'Mırıldayan tatlı dost',
      emoji: '🐱',
      price: 10,
      color: Color(0xFFFB923C),
    ),
    CompanionItem(
      id: 'baykus',
      name: 'Bilge Baykuş',
      subtitle: 'Kitapları seven uçar dost',
      emoji: '🦉',
      price: 18,
      color: Color(0xFF8B5CF6),
    ),
    CompanionItem(
      id: 'yunus',
      name: 'Neşeli Yunus',
      subtitle: 'Dalgalarda sıçrayan dost',
      emoji: '🐬',
      price: 25,
      color: Color(0xFF0EA5E9),
    ),
    CompanionItem(
      id: 'robot',
      name: 'Mini Robot',
      subtitle: 'Akıllı uçan yardımcı',
      emoji: '🤖',
      price: 35,
      color: Color(0xFF14B8A6),
    ),
    CompanionItem(
      id: 'yildiz',
      name: 'Kayan Yıldız',
      subtitle: 'Gökten inen ışık dostu',
      emoji: '⭐',
      price: 45,
      color: Color(0xFFF59E0B),
    ),
    CompanionItem(
      id: 'ejder',
      name: 'Minik Ejderha',
      subtitle: 'Uçan efsane kanatlı dost',
      emoji: '🐉',
      price: 65,
      color: Color(0xFFEF4444),
    ),
  ];
}
