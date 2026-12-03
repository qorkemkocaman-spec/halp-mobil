import 'dart:math';
import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/halp_theme.dart';

/// 🔒 Ebeveyn Kapısı, Gelişim Özeti, Günlük Süre Sınırı, Gizlilik Politikası & Veri Silme
class ParentCornerScreen extends StatefulWidget {
  const ParentCornerScreen({super.key});

  @override
  State<ParentCornerScreen> createState() => _ParentCornerScreenState();
}

class _ParentCornerScreenState extends State<ParentCornerScreen> {
  final _storage = HalpStorageService.instance;
  final _audio = HalpAudioService.instance;
  final _answerCtrl = TextEditingController();
  final _rng = Random();

  bool _unlocked = false;
  late int _a;
  late int _b;
  String? _gateError;

  @override
  void initState() {
    super.initState();
    _newQuestion();
  }

  void _newQuestion() {
    _a = 6 + _rng.nextInt(8);
    _b = 4 + _rng.nextInt(7);
    _answerCtrl.clear();
  }

  @override
  void dispose() {
    _answerCtrl.dispose();
    super.dispose();
  }

  void _checkGate() {
    final val = int.tryParse(_answerCtrl.text.trim());
    if (val == _a + _b) {
      _audio.playTap();
      setState(() {
        _unlocked = true;
        _gateError = null;
      });
    } else {
      _audio.playGentleNudge();
      setState(() {
        _gateError = 'Cevap doğru değil, tekrar deneyin.';
        _newQuestion();
      });
    }
  }

  Future<void> _confirmDeleteData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tüm Verileri ve Hesabı Sil?'),
        content: const Text(
          'Bu işlem cihazdaki oyuncu adını, yıldızları, kostümleri ve tüm oyun ilerlemelerini kalıcı olarak siler. Geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Evet, Kalıcı Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _storage.deleteAllAccountAndData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tüm uygulama verileri cihazdan kalıcı olarak silindi.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _storage,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: HalpTheme.bgCream,
          body: SafeArea(
            child: Column(
              children: [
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
                          '👨‍👩‍👧 Ebeveyn Köşesi',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: HalpTheme.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _unlocked ? _buildDashboard() : _buildGate(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGate() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFF3B82F6), width: 2.8),
      ),
      child: Column(
        children: [
          const Text('🔒', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 8),
          const Text(
            'Ebeveyn Doğrulaması',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: HalpTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Anne-Baba ayarlarına erişmek için aşağıdaki işlemi çözün:',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: HalpTheme.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '$_a + $_b = ?',
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E3A8A),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _answerCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                  decoration: InputDecoration(
                    hintText: '?',
                    filled: true,
                    fillColor: const Color(0xFFEEF2FF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onSubmitted: (_) => _checkGate(),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _checkGate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Giriş'),
              ),
            ],
          ),
          if (_gateError != null) ...[
            const SizedBox(height: 10),
            Text(
              _gateError!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    const limits = [0, 15, 20, 30, 45];
    final dinoCount = _storage.dinoStars.values.where((v) => v > 0).length;
    final boyamaCount = _storage.boyamaCompleted.length;
    final hafizaCount = _storage.hafizaStars.values.where((v) => v > 0).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Özet Kartları
        Row(
          children: [
            _statBox('★ ${_storage.totalStars}', 'Toplam Yıldız'),
            const SizedBox(width: 8),
            _statBox('${_storage.totalCompletedActivities}', 'Tamamlanan'),
            const SizedBox(width: 8),
            _statBox('${_storage.minutesToday} dk', 'Bugün'),
          ],
        ),
        const SizedBox(height: 14),
        // Oyun İlerleme Özeti
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: HalpTheme.borderWarm, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '📊 Faz 1 Gelişim Özeti',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: HalpTheme.textDark,
                ),
              ),
              const SizedBox(height: 10),
              _progressRow('🦕 Dinozor Kazı', dinoCount, 60, HalpTheme.dinoAmber),
              const SizedBox(height: 8),
              _progressRow('🎨 Boyama Defteri', boyamaCount, 20, HalpTheme.coralPink),
              const SizedBox(height: 8),
              _progressRow('🧠 Hafıza ve Bilgi', hafizaCount, 60, HalpTheme.lavender),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Günlük Süre Hatırlatıcısı
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFDE68A), width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '⏳ Göz Dinlendirme & Günlük Süre Sınırı',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: HalpTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: limits.map((dk) {
                  final active = _storage.dailyLimitMinutes == dk;
                  return InkWell(
                    onTap: () {
                      _audio.playTap();
                      _storage.setDailyLimitMinutes(dk);
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFFF59E0B)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: active
                              ? const Color(0xFFB45309)
                              : HalpTheme.borderWarm,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        dk == 0 ? 'Kapalı' : '$dk dk',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: active ? Colors.white : HalpTheme.textDark,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Gizlilik Politikası (Çocuk Uygulamaları Standardı)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFA7F3D0), width: 2),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🛡️ Gizlilik Politikası & Çocuk Güvenliği',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF065F46),
                ),
              ),
              SizedBox(height: 6),
              Text(
                '• Halp Mobil %100 reklamsız ve takipçisizdir.\n'
                '• Üçüncü taraf reklam SDK’sı, konum, kamera veya mikrofon izni kullanmaz.\n'
                '• Tüm sesler ve oyunlar cihaz içinde tamamen çevrimdışı çalışır.\n'
                '• Çocuğunuzun ilerleme ve isim bilgileri yalnızca bu cihazda yerel olarak saklanır; üçüncü taraflarla paylaşılmaz veya satılmaz.\n'
                '• İstediğiniz an aşağıdaki düğmeyle tüm verileri kalıcı olarak silebilirsiniz.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF065F46),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Uygulama İçi Hesap / Veri Silme
        ElevatedButton.icon(
          onPressed: _confirmDeleteData,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.delete_forever_rounded),
          label: const Text('Hesabı ve Tüm Yerel Verileri Sil'),
        ),
      ],
    );
  }

  Widget _statBox(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: HalpTheme.borderWarm, width: 2),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: HalpTheme.textDark,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: HalpTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _progressRow(String title, int done, int total, Color color) {
    final pct = (done / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13.5,
                color: HalpTheme.textDark,
              ),
            ),
            Text(
              '$done / $total',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: HalpTheme.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 10,
            backgroundColor: Colors.grey.shade200,
            color: color,
          ),
        ),
      ],
    );
  }
}
