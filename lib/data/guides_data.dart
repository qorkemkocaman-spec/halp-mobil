import 'package:flutter/material.dart';

/// Halp — Evrensel "Nasıl Oynanır?" Sesli Rehber Adımları (`ortak/rehber.js` dosyasından taşındı)
class GuideStep {
  final String icon;
  final String title;
  final String description;

  const GuideStep({
    required this.icon,
    required this.title,
    required this.description,
  });
}

class GameGuide {
  final String gameId;
  final String title;
  final String subtitle;
  final String audioClip;
  final Color themeColor;
  final List<GuideStep> steps;

  const GameGuide({
    required this.gameId,
    required this.title,
    required this.subtitle,
    required this.audioClip,
    required this.themeColor,
    required this.steps,
  });
}

class GuidesData {
  static const Map<String, GameGuide> all = {
    'dinozor': GameGuide(
      gameId: 'dinozor',
      title: 'Dinozor Kazı Nasıl Oynanır?',
      subtitle: 'Halp sana kısaca anlatıyor:',
      audioClip: 'nasil_dinozor',
      themeColor: Color(0xFFD97706),
      steps: [
        GuideStep(
          icon: '⛏️',
          title: 'Parmağınla kumu kaz',
          description: 'Toprak alanın üzerinde parmağını gezdirerek kumu temizle!',
        ),
        GuideStep(
          icon: '🦴',
          title: 'Fosil kemiklerini bul',
          description: 'Gömülü tüm kemikleri ortaya çıkarınca dinozor fosili tamamlanır!',
        ),
        GuideStep(
          icon: '🖌️🦕',
          title: 'Takılırsan Halp yardım eder',
          description: 'Halp Fırça İpucu tuşuna basıp bir kemiği anında ortaya çıkarabilirsin!',
        ),
      ],
    ),
    'boyama': GameGuide(
      gameId: 'boyama',
      title: 'Boyama ve Çizim Defteri Nasıl Oynanır?',
      subtitle: 'Halp sana kısaca anlatıyor:',
      audioClip: 'nasil_boyama',
      themeColor: Color(0xFFFF5C93),
      steps: [
        GuideStep(
          icon: '🎨',
          title: 'Renk seç ve dokunarak boya',
          description: 'Aşağıdan sevdiğin rengi seç, resmin parçalarına dokunup renklendir!',
        ),
        GuideStep(
          icon: '🖌️✨',
          title: 'Fırça ve çıkartmalar kullan',
          description: 'Fırçayla özgürce çizim yap, yıldız ve gökkuşağı çıkartmaları yapıştır!',
        ),
        GuideStep(
          icon: '⭐🎨',
          title: 'Tamamla ve yıldız kazan',
          description: 'Resmin bitince Resmi Tamamladım tuşuna bas ve yıldızlarını kap!',
        ),
      ],
    ),
    'hafiza': GameGuide(
      gameId: 'hafiza',
      title: 'Hafıza ve Bilgi Nasıl Oynanır?',
      subtitle: 'Halp sana kısaca anlatıyor:',
      audioClip: 'nasil_hafiza',
      themeColor: Color(0xFF7B61FF),
      steps: [
        GuideStep(
          icon: '🖼️',
          title: 'İki kart aç',
          description: 'Kapalı kartlara dokun, resimlerini gör ve yerlerini aklında tut.',
        ),
        GuideStep(
          icon: '✨',
          title: 'Aynı çifti eşleştir',
          description: 'Aynı iki resmi bulunca kartlar açılır ve Halp sana bilgi anlatır!',
        ),
        GuideStep(
          icon: '🏆',
          title: 'Tüm çiftleri bul',
          description: 'Bütün kartları eşleştir, yıldızları ve bilgileri kazan!',
        ),
      ],
    ),
    'sudoku': GameGuide(
      gameId: 'sudoku',
      title: 'Çocuk Sudokusu Nasıl Oynanır?',
      subtitle: 'Halp sana kısaca anlatıyor:',
      audioClip: 'nasil_sudoku',
      themeColor: Color(0xFF2EC4B6),
      steps: [
        GuideStep(
          icon: '⬜',
          title: 'Boş kutuya dokun',
          description: 'Tahtada doldurmak istediğin boş bir kare seç.',
        ),
        GuideStep(
          icon: '🦁',
          title: 'Aşağıdan şekil seç',
          description: 'Her satırda ve sütunda aynı şekil yalnızca bir kez olmalı!',
        ),
        GuideStep(
          icon: '⭐',
          title: 'Tüm kareleri tamamla',
          description: 'Takılırsan Halp’e Sor tuşuna bas, yıldızları topla!',
        ),
      ],
    ),
    'matematik': GameGuide(
      gameId: 'matematik',
      title: 'Matematik ve Örüntü Nasıl Oynanır?',
      subtitle: 'Halp sana kısaca anlatıyor:',
      audioClip: 'nasil_matematik',
      themeColor: Color(0xFFFF7B54),
      steps: [
        GuideStep(
          icon: '👆',
          title: 'Dokunarak say',
          description: 'Nesnelere tek tek dokunup sayabilir ya da örüntü sırasına bakabilirsin.',
        ),
        GuideStep(
          icon: '🔢',
          title: 'Doğru cevabı seç',
          description: 'Aşağıdaki büyük kartlardan doğru sayıyı veya sıradaki şekli seç!',
        ),
        GuideStep(
          icon: '💡',
          title: 'Yardım isteyebilirsin',
          description: 'Zorlanırsan Halp’e Sor tuşuna bas, yanlış şıkları eleyelim!',
        ),
      ],
    ),
  };

  static GameGuide? byId(String id) => all[id];
}
