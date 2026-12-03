import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halp_mobil/data/companions_data.dart';
import 'package:halp_mobil/data/costumes_data.dart';
import 'package:halp_mobil/data/games_catalog.dart';
import 'package:halp_mobil/data/guides_data.dart';
import 'package:halp_mobil/screens/home_screen.dart';
import 'package:halp_mobil/theme/halp_theme.dart';

void main() {
  test('Tüm kostüm, rehber ve oyun metinlerinde yasaklı sembol/ifade yoktur', () {
    const banned = [
      '🧙',
      '🔮',
      '🪄',
      '🏴‍☠️',
      '🍾',
      '🃏',
      'rebirth',
      'büyücü',
      'sihir',
      'şövalye',
    ];

    void checkText(String text, String source) {
      final lower = text.toLowerCase();
      for (final b in banned) {
        expect(
          lower.contains(b.toLowerCase()),
          isFalse,
          reason: 'Yasaklı ifade "$b" şurada bulundu: $source -> "$text"',
        );
      }
    }

    for (final s in CostumesData.sets) {
      checkText('${s.emoji} ${s.name}', 'CostumeSet:${s.id}');
    }
    for (final p in CostumesData.parts) {
      checkText('${p.emoji} ${p.name} ${p.setName} ${p.description}', 'CostumePart:${p.id}');
    }
    for (final g in GamesCatalog.all) {
      checkText('${g.iconEmoji} ${g.title} ${g.description} ${g.badge}', 'Game:${g.id}');
    }
    for (final guide in GuidesData.all.values) {
      checkText('${guide.title} ${guide.subtitle}', 'Guide:${guide.gameId}');
      for (final st in guide.steps) {
        checkText('${st.icon} ${st.title} ${st.description}', 'GuideStep:${guide.gameId}');
      }
    }
  });

  test('10 tam set (60 parça), 6 yoldaş ve 17 oyun kataloğu eksiksizdir', () {
    expect(CostumesData.slots.length, 6);
    expect(CostumesData.parts.length, 60);
    expect(CompanionsData.all.length, 6);
    expect(GamesCatalog.all.length, 17);
    expect(GamesCatalog.phase1Games.length, 3);
    expect(GuidesData.byId('dinozor')?.audioClip, 'nasil_dinozor');
    expect(GuidesData.byId('boyama')?.audioClip, 'nasil_boyama');
    expect(GuidesData.byId('hafiza')?.audioClip, 'nasil_hafiza');
  });

  test('Yıldız Işıltısı seviye etiketi ve parlaklık hesabı doğrudur', () {
    expect(const UpgradeLevel(plus: 0, isilti: 0).label, '+0');
    expect(const UpgradeLevel(plus: 5, isilti: 0).label, '+5');
    expect(const UpgradeLevel(plus: 7, isilti: 3).label, '★3 Işıltı');
    expect(const UpgradeLevel(plus: 7, isilti: 5).brightnessPercent, 100);
  });

  testWidgets('Ana Menü telefon ve masaüstü ekranlarda taşma olmadan çizilir',
      (tester) async {
    for (final size in const [Size(390, 844), Size(1024, 720)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: HalpTheme.buildTheme(),
          home: const HomeScreen(),
        ),
      );
      await tester.pump();

      expect(find.text('Halp ile Öğren!'), findsOneWidget);
      expect(find.text('Dinozor Kazı'), findsOneWidget);
      expect(find.text('Boyama ve Çizim Defteri'), findsOneWidget);
      expect(find.text('Hafıza ve Bilgi'), findsOneWidget);
    }
  });
}
