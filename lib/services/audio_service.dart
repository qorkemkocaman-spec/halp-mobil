import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Halp Mobil — Tamamen Çevrimdışı Native Ses Motoru & "Dinlemeden Geçme" Kilidi
/// - Tüm 352 gerçek Halp MP3 kaydı uygulama içine gömülüdür (`assets/audio/halp/`).
/// - Oyun efektleri (tık, yerleştir, nazik uyarı, ipucu, zafer melodisi) saf Dart
///   ile bellekte WAV sentezlenerek harici dosya olmadan çalınır.
/// - 3 katmanlı güvenlik zamanlayıcısı sayesinde sessiz modda veya hata durumunda
///   "Dinlemeden Geçme" kilidi ASLA takılı kalmaz.
class HalpAudioService {
  HalpAudioService._internal();
  static final HalpAudioService instance = HalpAudioService._internal();

  final AudioPlayer _voicePlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  final ValueNotifier<bool> soundEnabled = ValueNotifier<bool>(true);
  final ValueNotifier<bool> isSpeaking = ValueNotifier<bool>(false);

  int _sequenceToken = 0;
  Timer? _clipWatchdog;
  Timer? _queueGapTimer;
  StreamSubscription<void>? _completeSub;
  StreamSubscription<Duration>? _durationSub;
  VoidCallback? _currentOnEnd;

  // Önbelleğe alınmış sentezlenmiş WAV efektleri
  final Map<String, Uint8List> _sfxCache = {};

  Future<void> init({bool initialEnabled = true}) async {
    soundEnabled.value = initialEnabled;
    try {
      await _voicePlayer.setReleaseMode(ReleaseMode.stop);
      await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
      _completeSub?.cancel();
      _completeSub = _voicePlayer.onPlayerComplete.listen((_) {
        _finishCurrentClip();
      });
      _durationSub?.cancel();
      _durationSub = _voicePlayer.onDurationChanged.listen((dur) {
        if (dur.inMilliseconds > 0 && isSpeaking.value) {
          _clipWatchdog?.cancel();
          final safeMs = (dur.inMilliseconds + 2500).clamp(3000, 24000);
          _clipWatchdog = Timer(Duration(milliseconds: safeMs), () {
            _finishCurrentClip();
          });
        }
      });
    } catch (_) {
      // Ses motoru başlatılamazsa sessiz devam et, uygulama asla çökmez
    }
  }

  void setEnabled(bool enabled) {
    soundEnabled.value = enabled;
    if (!enabled) {
      stopVoice();
    } else {
      playTap();
    }
  }

  bool toggleEnabled() {
    setEnabled(!soundEnabled.value);
    return soundEnabled.value;
  }

  void _clearTimers() {
    _clipWatchdog?.cancel();
    _clipWatchdog = null;
    _queueGapTimer?.cancel();
    _queueGapTimer = null;
  }

  void _finishCurrentClip() {
    _clipWatchdog?.cancel();
    _clipWatchdog = null;
    final cb = _currentOnEnd;
    _currentOnEnd = null;
    if (cb != null) {
      cb();
    } else {
      isSpeaking.value = false;
    }
  }

  /// Devam eden Halp konuşmasını durdurur ve dinleme kilidini açar.
  Future<void> stopVoice() async {
    _sequenceToken++;
    _clearTimers();
    _currentOnEnd = null;
    isSpeaking.value = false;
    try {
      await _voicePlayer.stop();
    } catch (_) {}
  }

  /// Tek bir Halp MP3 klibini çevrimdışı oynatır (`assets/audio/halp/<clipId>.mp3`).
  Future<void> speakClip(String clipId) async {
    if (!soundEnabled.value || clipId.isEmpty) {
      isSpeaking.value = false;
      return;
    }
    await speakSequence([clipId]);
  }

  /// Birden fazla Halp MP3 klibini art arda doğal akışla oynatır (ör. zafer_3 + dino_1).
  Future<void> speakSequence(List<String> clipIds) async {
    final cleaned = clipIds.where((c) => c.trim().isNotEmpty).toList();
    if (!soundEnabled.value || cleaned.isEmpty) {
      isSpeaking.value = false;
      return;
    }

    _sequenceToken++;
    final myToken = _sequenceToken;
    _clearTimers();
    _currentOnEnd = null;
    try {
      await _voicePlayer.stop();
    } catch (_) {}

    isSpeaking.value = true;
    int idx = 0;

    Future<void> playNext() async {
      if (!soundEnabled.value || myToken != _sequenceToken) {
        if (myToken == _sequenceToken) isSpeaking.value = false;
        return;
      }
      if (idx >= cleaned.length) {
        isSpeaking.value = false;
        return;
      }

      final clipId = cleaned[idx++];
      bool finished = false;

      void done() {
        if (finished) return;
        finished = true;
        _clipWatchdog?.cancel();
        _clipWatchdog = null;
        if (myToken != _sequenceToken) return;
        if (idx < cleaned.length) {
          _queueGapTimer = Timer(const Duration(milliseconds: 240), () {
            playNext();
          });
        } else {
          isSpeaking.value = false;
        }
      }

      _currentOnEnd = done;
      // Güvenli üst sınır zamanlayıcısı: ses olayı gelmese bile çocuk asla takılı kalmaz
      _clipWatchdog = Timer(const Duration(seconds: 18), done);

      try {
        await _voicePlayer.play(AssetSource('audio/halp/$clipId.mp3'));
      } catch (_) {
        done();
      }
    }

    await playNext();
  }

  /// Yıldız sayısına göre 1-1 eşleşen zafer sesini (ve varsa ek bilgi klibini) çalar.
  Future<void> speakVictory({
    required int stars,
    String? infoClipId,
  }) async {
    final clamped = stars.clamp(1, 3);
    final victoryClip = clamped == 3
        ? 'zafer_3'
        : (clamped == 2 ? 'zafer_2' : 'zafer_1');
    final clips = <String>[victoryClip];
    if (infoClipId != null && infoClipId.isNotEmpty) {
      clips.add(infoClipId);
    }
    await speakSequence(clips);
  }

  // =========================================================================
  // ÇEVRİMDIŞI SENTEZLENMİŞ ÇOCUK DOSTU SES EFEKTLERİ (Saf Dart WAV Üretici)
  // =========================================================================

  Future<void> _playSfx(String key, List<_ToneSpec> tones) async {
    if (!soundEnabled.value) return;
    try {
      final bytes = _sfxCache.putIfAbsent(key, () => _synthesizeWav(tones));
      await _sfxPlayer.stop();
      await _sfxPlayer.play(BytesSource(bytes));
    } catch (_) {}
  }

  void playTap() => _playSfx('tap', const [
        _ToneSpec(freq: 520, endFreq: 630, startSec: 0, durSec: 0.08, gain: 0.22),
      ]);

  void playPlace() => _playSfx('place', const [
        _ToneSpec(freq: 440, endFreq: 660, startSec: 0, durSec: 0.09, gain: 0.24),
        _ToneSpec(freq: 660, endFreq: 784, startSec: 0.05, durSec: 0.11, gain: 0.22),
      ]);

  void playGentleNudge() => _playSfx('nudge', const [
        _ToneSpec(freq: 330, endFreq: 290, startSec: 0, durSec: 0.12, gain: 0.20),
        _ToneSpec(freq: 270, endFreq: 240, startSec: 0.11, durSec: 0.14, gain: 0.18),
      ]);

  void playHint() => _playSfx('hint', const [
        _ToneSpec(freq: 523.25, startSec: 0.00, durSec: 0.12, gain: 0.22),
        _ToneSpec(freq: 659.25, startSec: 0.09, durSec: 0.14, gain: 0.22),
        _ToneSpec(freq: 783.99, startSec: 0.18, durSec: 0.22, gain: 0.24),
      ]);

  void playUpgrade() => _playSfx('upgrade', const [
        _ToneSpec(freq: 440, endFreq: 520, startSec: 0.0, durSec: 0.08, gain: 0.24),
        _ToneSpec(freq: 659.25, startSec: 0.09, durSec: 0.12, gain: 0.24),
        _ToneSpec(freq: 880, endFreq: 1046.5, startSec: 0.19, durSec: 0.22, gain: 0.26),
      ]);

  void playSparkleFanfare() => _playSfx('sparkle', const [
        _ToneSpec(freq: 523.25, startSec: 0.00, durSec: 0.18, gain: 0.22),
        _ToneSpec(freq: 659.25, startSec: 0.07, durSec: 0.18, gain: 0.22),
        _ToneSpec(freq: 783.99, startSec: 0.14, durSec: 0.18, gain: 0.22),
        _ToneSpec(freq: 1046.50, startSec: 0.21, durSec: 0.24, gain: 0.24),
        _ToneSpec(freq: 1318.50, startSec: 0.28, durSec: 0.30, gain: 0.24),
      ]);

  void playVictoryFanfare() => _playSfx('victory', const [
        _ToneSpec(freq: 523.25, startSec: 0.00, durSec: 0.14, gain: 0.24),
        _ToneSpec(freq: 659.25, startSec: 0.12, durSec: 0.14, gain: 0.24),
        _ToneSpec(freq: 783.99, startSec: 0.24, durSec: 0.14, gain: 0.24),
        _ToneSpec(freq: 1046.50, startSec: 0.36, durSec: 0.30, gain: 0.26),
        _ToneSpec(freq: 880.00, startSec: 0.56, durSec: 0.14, gain: 0.22),
        _ToneSpec(freq: 1046.50, startSec: 0.70, durSec: 0.38, gain: 0.28),
      ]);

  Uint8List _synthesizeWav(List<_ToneSpec> tones) {
    const int sampleRate = 22050;
    double maxEnd = 0.1;
    for (final t in tones) {
      if (t.startSec + t.durSec > maxEnd) maxEnd = t.startSec + t.durSec;
    }
    final int totalSamples = ((maxEnd + 0.03) * sampleRate).ceil();
    final Float64List mix = Float64List(totalSamples);

    for (final t in tones) {
      final int startIdx = (t.startSec * sampleRate).round();
      final int len = (t.durSec * sampleRate).round();
      double phase = 0;
      for (int i = 0; i < len && (startIdx + i) < totalSamples; i++) {
        final double progress = i / max(1, len);
        final double f = t.endFreq != null
            ? t.freq + (t.endFreq! - t.freq) * progress
            : t.freq;
        phase += 2 * pi * f / sampleRate;
        // Yumuşak envelope (tıklama olmadan)
        double env = 1.0;
        if (progress < 0.08) {
          env = progress / 0.08;
        } else if (progress > 0.65) {
          env = (1.0 - progress) / 0.35;
        }
        mix[startIdx + i] += sin(phase) * t.gain * env;
      }
    }

    final int dataSize = totalSamples * 2;
    final ByteData header = ByteData(44 + dataSize);
    void writeAscii(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        header.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    header.setUint32(4, 36 + dataSize, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little); // PCM
    header.setUint16(22, 1, Endian.little); // Mono
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * 2, Endian.little);
    header.setUint16(32, 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    header.setUint32(40, dataSize, Endian.little);

    for (int i = 0; i < totalSamples; i++) {
      final double clamped = mix[i].clamp(-0.95, 0.95);
      header.setInt16(44 + i * 2, (clamped * 32767).round(), Endian.little);
    }
    return header.buffer.asUint8List();
  }

  void dispose() {
    _clearTimers();
    _completeSub?.cancel();
    _durationSub?.cancel();
    _voicePlayer.dispose();
    _sfxPlayer.dispose();
  }
}

class _ToneSpec {
  final double freq;
  final double? endFreq;
  final double startSec;
  final double durSec;
  final double gain;

  const _ToneSpec({
    required this.freq,
    this.endFreq,
    required this.startSec,
    required this.durSec,
    required this.gain,
  });
}
