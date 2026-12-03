import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:xml/xml.dart';
import '../../services/audio_service.dart';
import '../../services/data_loader.dart';
import '../../services/storage_service.dart';
import '../../theme/halp_theme.dart';
import '../../widgets/halp_guide_dialog.dart';
import '../../widgets/halp_mascot.dart';
import '../../widgets/halp_speech_bar.dart';
import '../../widgets/halp_victory_dialog.dart';

class _VectorShape {
  final Path path;
  final bool colorable;
  final Color defaultFill;
  final Color? strokeColor;
  final double strokeWidth;
  Color currentFill;

  _VectorShape({
    required this.path,
    required this.colorable,
    required this.defaultFill,
    required this.strokeColor,
    required this.strokeWidth,
  }) : currentFill = defaultFill;
}

class _BrushStroke {
  final List<Offset> points;
  final Color color;
  final double width;
  final bool isEraser;
  final bool mirror;

  _BrushStroke({
    required this.points,
    required this.color,
    required this.width,
    required this.isEraser,
    required this.mirror,
  });
}

class _StickerStamp {
  final String emoji;
  final Offset pos;
  final bool mirror;

  const _StickerStamp({
    required this.emoji,
    required this.pos,
    required this.mirror,
  });
}

class _UndoEntry {
  final String type; // 'region', 'stroke', 'sticker'
  final int? regionIdx;
  final Color? oldColor;

  const _UndoEntry({required this.type, this.regionIdx, this.oldColor});
}

enum _BoyamaTool { bucket, brush, sticker, eraser }

/// 2. Oyun — Boyama ve Çizim Defteri (Native Vektör Hit-Test Boyama + Serbest & Ayna Çizim)
class BoyamaGameScreen extends StatefulWidget {
  const BoyamaGameScreen({super.key});

  @override
  State<BoyamaGameScreen> createState() => _BoyamaGameScreenState();
}

class _BoyamaGameScreenState extends State<BoyamaGameScreen> {
  static const double _cw = 640;
  static const double _ch = 480;

  static const List<MapEntry<String, Color>> _palette = [
    MapEntry('Kırmızı', Color(0xFFFF4D5A)),
    MapEntry('Turuncu', Color(0xFFFF922B)),
    MapEntry('Sarı', Color(0xFFFFD43B)),
    MapEntry('Açık Yeşil', Color(0xFF69DB7C)),
    MapEntry('Yeşil', Color(0xFF22A559)),
    MapEntry('Turkuaz', Color(0xFF22B8CF)),
    MapEntry('Mavi', Color(0xFF339AF0)),
    MapEntry('Lacivert', Color(0xFF4263EB)),
    MapEntry('Mor', Color(0xFF9775FA)),
    MapEntry('Pembe', Color(0xFFF06595)),
    MapEntry('Kahverengi', Color(0xFFA66A38)),
    MapEntry('Beyaz', Color(0xFFFFFFFF)),
  ];

  static const List<String> _stickers = ['⭐', '🌈', '❤️', '🌸', '🦋', '☀️', '👑', '🚀'];

  final _audio = HalpAudioService.instance;
  final _storage = HalpStorageService.instance;
  final _loader = HalpDataLoader.instance;

  bool _inCanvas = false;
  bool _guideShownOnce = false;
  BoyamaTemplate? _activeTemplate;
  bool _mirrorMode = false;

  List<_VectorShape> _shapes = [];
  final List<_BrushStroke> _strokes = [];
  final List<_StickerStamp> _stickersPlaced = [];
  final List<_UndoEntry> _undoStack = [];

  _BoyamaTool _tool = _BoyamaTool.bucket;
  Color _activeColor = _palette.first.value;
  String _activeSticker = _stickers.first;
  String _speechText = '';
  HalpMood _halpMood = HalpMood.mutlu;

  @override
  void dispose() {
    _audio.stopVoice();
    super.dispose();
  }

  void _openPage(BoyamaTemplate? template, {bool mirror = false}) {
    _audio.stopVoice();
    final shapes = template != null ? _parseSvgShapes(template.svg) : <_VectorShape>[];

    setState(() {
      _inCanvas = true;
      _activeTemplate = template;
      _mirrorMode = mirror;
      _shapes = shapes;
      _strokes.clear();
      _stickersPlaced.clear();
      _undoStack.clear();
      _activeColor = _palette.first.value;
      _tool = template != null ? _BoyamaTool.bucket : _BoyamaTool.brush;
      _halpMood = HalpMood.mutlu;
      _speechText = mirror
          ? '🪞 Yansımalı Ayna açık! Bir tarafa çiz, diğer tarafta aynısı hemen oluşsun!'
          : (template != null
              ? 'Aşağıdan renk seç ve resmin en az %60’ını boyayıp yıldız kap!'
              : 'Parmağınla özgürce çizim yap ve çıkartmalar yapıştır!');
    });

    if (!_guideShownOnce) {
      _guideShownOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) HalpGuideDialog.show(context, 'boyama');
      });
    }
  }

  List<_VectorShape> _parseSvgShapes(String svgStr) {
    final result = <_VectorShape>[];
    try {
      final doc = XmlDocument.parse(svgStr);
      for (final node in doc.descendants.whereType<XmlElement>()) {
        final tag = node.name.local;
        if (!const {'rect', 'circle', 'ellipse', 'polygon', 'path', 'line'}
            .contains(tag)) {
          continue;
        }
        Path? path;
        if (tag == 'rect') {
          final x = double.tryParse(node.getAttribute('x') ?? '0') ?? 0;
          final y = double.tryParse(node.getAttribute('y') ?? '0') ?? 0;
          final w = double.tryParse(node.getAttribute('width') ?? '0') ?? 0;
          final h = double.tryParse(node.getAttribute('height') ?? '0') ?? 0;
          final rx = double.tryParse(node.getAttribute('rx') ?? '0') ?? 0;
          path = Path();
          if (rx > 0) {
            path.addRRect(RRect.fromRectAndRadius(
                Rect.fromLTWH(x, y, w, h), Radius.circular(rx)));
          } else {
            path.addRect(Rect.fromLTWH(x, y, w, h));
          }
        } else if (tag == 'circle') {
          final cx = double.tryParse(node.getAttribute('cx') ?? '0') ?? 0;
          final cy = double.tryParse(node.getAttribute('cy') ?? '0') ?? 0;
          final r = double.tryParse(node.getAttribute('r') ?? '0') ?? 0;
          path = Path()
            ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
        } else if (tag == 'ellipse') {
          final cx = double.tryParse(node.getAttribute('cx') ?? '0') ?? 0;
          final cy = double.tryParse(node.getAttribute('cy') ?? '0') ?? 0;
          final rx = double.tryParse(node.getAttribute('rx') ?? '0') ?? 0;
          final ry = double.tryParse(node.getAttribute('ry') ?? '0') ?? 0;
          path = Path()
            ..addOval(Rect.fromCenter(
                center: Offset(cx, cy), width: rx * 2, height: ry * 2));
        } else if (tag == 'polygon') {
          final raw = (node.getAttribute('points') ?? '').trim();
          final coords = raw
              .split(RegExp(r'[\s,]+'))
              .where((s) => s.isNotEmpty)
              .map((s) => double.tryParse(s) ?? 0)
              .toList();
          if (coords.length >= 4) {
            path = Path()..moveTo(coords[0], coords[1]);
            for (int i = 2; i + 1 < coords.length; i += 2) {
              path.lineTo(coords[i], coords[i + 1]);
            }
            path.close();
          }
        } else if (tag == 'line') {
          final x1 = double.tryParse(node.getAttribute('x1') ?? '0') ?? 0;
          final y1 = double.tryParse(node.getAttribute('y1') ?? '0') ?? 0;
          final x2 = double.tryParse(node.getAttribute('x2') ?? '0') ?? 0;
          final y2 = double.tryParse(node.getAttribute('y2') ?? '0') ?? 0;
          path = Path()
            ..moveTo(x1, y1)
            ..lineTo(x2, y2);
        } else if (tag == 'path') {
          final d = node.getAttribute('d') ?? '';
          if (d.isNotEmpty) {
            path = parseSvgPathData(d);
          }
        }

        if (path == null) continue;

        // transform="rotate(deg cx cy)" desteği
        final transform = node.getAttribute('transform');
        if (transform != null && transform.startsWith('rotate(')) {
          final nums = RegExp(r'-?\d+(\.\d+)?')
              .allMatches(transform)
              .map((m) => double.parse(m.group(0)!))
              .toList();
          if (nums.isNotEmpty) {
            final rad = nums[0] * pi / 180.0;
            final cx = nums.length >= 3 ? nums[1] : 0.0;
            final cy = nums.length >= 3 ? nums[2] : 0.0;
            final mat = Matrix4.translationValues(cx, cy, 0) *
                Matrix4.rotationZ(rad) *
                Matrix4.translationValues(-cx, -cy, 0);
            path = path.transform(mat.storage);
          }
        }

        final colorable = node.getAttribute('data-boyama') == '1';
        final fillAttr = node.getAttribute('fill');
        final strokeAttr = node.getAttribute('stroke');
        final strokeW =
            double.tryParse(node.getAttribute('stroke-width') ?? '0') ?? 0;

        result.add(_VectorShape(
          path: path,
          colorable: colorable,
          defaultFill: _parseColor(fillAttr, fallback: Colors.transparent),
          strokeColor: strokeAttr != null && strokeAttr != 'none'
              ? _parseColor(strokeAttr, fallback: const Color(0xFF2B3044))
              : null,
          strokeWidth: strokeW,
        ));
      }
    } catch (_) {}
    return result;
  }

  Color _parseColor(String? hex, {required Color fallback}) {
    if (hex == null || hex.isEmpty || hex == 'none') return fallback;
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final val = int.tryParse('FF$clean', radix: 16);
      if (val != null) return Color(val);
    }
    return fallback;
  }

  // ===== İLERLEME & YILDIZ HESABI =====

  int get _templateColorableCount =>
      _shapes.where((s) => s.colorable).length;

  int get _templateColoredCount => _shapes
      .where((s) => s.colorable && s.currentFill != const Color(0xFFFFFFFF))
      .length;

  int get _nonEraserStrokeCount =>
      _strokes.where((s) => !s.isEraser).length;

  int get _progressPercent {
    if (_activeTemplate != null) {
      final total = _templateColorableCount;
      if (total == 0) return 0;
      final extra = (_nonEraserStrokeCount * 0.4 + _stickersPlaced.length * 0.8)
          .floor();
      final effective = (_templateColoredCount + extra).clamp(0, total);
      return ((effective / total) * 100).round();
    } else {
      final score = _nonEraserStrokeCount + _stickersPlaced.length * 2;
      return ((score / 6.0) * 100).round().clamp(0, 100);
    }
  }

  bool get _isReadyToComplete {
    if (_activeTemplate != null) {
      return _progressPercent >= 60;
    }
    return _nonEraserStrokeCount >= 6 || _stickersPlaced.length >= 3;
  }

  // ===== ETKİLEŞİMLER =====

  Offset _toCanvasPoint(Offset localPos, Size size) {
    return Offset(
      (localPos.dx / size.width) * _cw,
      (localPos.dy / size.height) * _ch,
    );
  }

  void _handleTap(Offset localPos, Size size) {
    final pt = _toCanvasPoint(localPos, size);
    if (_tool == _BoyamaTool.bucket && _activeTemplate != null) {
      // Üstten alta doğru (ters sıra) hit-test
      for (int i = _shapes.length - 1; i >= 0; i--) {
        final s = _shapes[i];
        if (!s.colorable) continue;
        if (s.path.contains(pt)) {
          _undoStack.add(_UndoEntry(
            type: 'region',
            regionIdx: i,
            oldColor: s.currentFill,
          ));
          if (_undoStack.length > 40) _undoStack.removeAt(0);
          setState(() {
            s.currentFill = _activeColor;
          });
          _audio.playTap();
          return;
        }
      }
    } else if (_tool == _BoyamaTool.sticker) {
      _undoStack.add(const _UndoEntry(type: 'sticker'));
      setState(() {
        _stickersPlaced.add(_StickerStamp(
          emoji: _activeSticker,
          pos: pt,
          mirror: _mirrorMode,
        ));
      });
      _audio.playPlace();
    }
  }

  void _handlePanStart(Offset localPos, Size size) {
    if (_tool != _BoyamaTool.brush && _tool != _BoyamaTool.eraser) return;
    final pt = _toCanvasPoint(localPos, size);
    _undoStack.add(const _UndoEntry(type: 'stroke'));
    setState(() {
      _strokes.add(_BrushStroke(
        points: [pt],
        color: _activeColor,
        width: _tool == _BoyamaTool.eraser ? 34 : 16,
        isEraser: _tool == _BoyamaTool.eraser,
        mirror: _mirrorMode,
      ));
    });
  }

  void _handlePanUpdate(Offset localPos, Size size) {
    if (_tool != _BoyamaTool.brush && _tool != _BoyamaTool.eraser) return;
    if (_strokes.isEmpty) return;
    final pt = _toCanvasPoint(localPos, size);
    setState(() {
      _strokes.last.points.add(pt);
    });
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _audio.playTap();
    final last = _undoStack.removeLast();
    setState(() {
      if (last.type == 'region' && last.regionIdx != null && last.oldColor != null) {
        _shapes[last.regionIdx!].currentFill = last.oldColor!;
      } else if (last.type == 'stroke' && _strokes.isNotEmpty) {
        _strokes.removeLast();
      } else if (last.type == 'sticker' && _stickersPlaced.isNotEmpty) {
        _stickersPlaced.removeLast();
      }
    });
  }

  Future<void> _finishPainting() async {
    if (!_isReadyToComplete) {
      _audio.playGentleNudge();
      setState(() {
        _halpMood = HalpMood.merakli;
        _speechText = _activeTemplate != null
            ? 'Henüz resmin %$_progressPercent’i boyandı! Yıldız kazanmak için en az %60’ını renklendirelim!'
            : 'Sayfa henüz çok boş! Yıldız kazanmak için biraz daha çizim veya çıkartma ekle!';
      });
      return;
    }

    final pageId = _activeTemplate?.id ?? (_mirrorMode ? 'simetri' : 'serbest');
    final fullPainted = _activeTemplate != null && _progressPercent >= 90;
    final rewardStars = fullPainted ? 3 : 2;
    final earnedNewStars = await _storage.recordBoyamaPage(pageId, rewardStars);

    if (!mounted) return;
    final action = await HalpVictoryDialog.show(
      context,
      stars: earnedNewStars ? rewardStars : 0,
      heroEmoji: earnedNewStars
          ? (rewardStars == 3 ? '🎨⭐⭐⭐' : '🎨⭐⭐')
          : '🎨✨',
      title: fullPainted
          ? 'Usta Ressam ${_storage.displayName}!'
          : 'Harika Bir Ressamsın, ${_storage.displayName}!',
      subtitle: earnedNewStars
          ? 'Resmin muhteşem oldu! Ortak havuza +$rewardStars Yıldız eklendi!'
          : 'Bu resmi bir kez daha harika boyadın!',
      showNextButton: false,
      playStarVictoryVoice: earnedNewStars,
    );

    if (!mounted) return;
    if (action == VictoryAction.map) {
      setState(() => _inCanvas = false);
    } else if (action == VictoryAction.replay) {
      _openPage(_activeTemplate, mirror: _mirrorMode);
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
            child: _inCanvas ? _buildCanvasView() : _buildGalleryView(),
          ),
        );
      },
    );
  }

  Widget _buildGalleryView() {
    final templates = _loader.boyamaTemplates;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              _circleBtn('⬅️', () {
                _audio.playTap();
                Navigator.of(context).pop();
              }),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  '🎨 Boyama Defteri',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: HalpTheme.textDark,
                  ),
                ),
              ),
              _starPill(),
              const SizedBox(width: 8),
              _soundBtn(),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Serbest & Yansımalı Ayna + Nasıl Oynanır
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: HalpTheme.borderWarm, width: 2),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _audio.playTap();
                                _openPage(null, mirror: false);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: HalpTheme.coralPink,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Text('🖌️', style: TextStyle(fontSize: 18)),
                              label: const Text('Serbest Çiz'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _audio.playTap();
                                _openPage(null, mirror: true);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: HalpTheme.lavender,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Text('🪞', style: TextStyle(fontSize: 18)),
                              label: const Text('Ayna Çizim'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              HalpGuideDialog.show(context, 'boyama'),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: Color(0xFFD98A00), width: 2),
                            backgroundColor: const Color(0xFFFFF8E1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Text('❓', style: TextStyle(fontSize: 16)),
                          label: const Text(
                            'Nasıl Oynanır? (Halp Anlatsın)',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF9C5800),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '🖼️ 20 Boyama Sayfası (${_storage.boyamaCompleted.length}/20 Tamamlandı)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: HalpTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: templates.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, idx) {
                    final tpl = templates[idx];
                    final done = _storage.boyamaCompleted.contains(tpl.id);
                    return InkWell(
                      onTap: () {
                        _audio.playTap();
                        _openPage(tpl);
                      },
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: done
                                ? HalpTheme.leafGreen
                                : HalpTheme.borderWarm,
                            width: done ? 2.8 : 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Container(
                                        color: const Color(0xFFFAFAFA),
                                        child: SvgPicture.string(
                                          tpl.svg,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (done)
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: HalpTheme.leafGreen,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Text(
                                          '✓ ★',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${tpl.icon} ${tpl.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: HalpTheme.textDark,
                              ),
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
    );
  }

  Widget _buildCanvasView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
      child: Column(
        children: [
          // Üst Bar
          Row(
            children: [
              _circleBtn('🖼️', () {
                _audio.stopVoice();
                _audio.playTap();
                setState(() => _inCanvas = false);
              }),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _activeTemplate != null
                      ? '${_activeTemplate!.icon} ${_activeTemplate!.name}'
                      : (_mirrorMode ? '🪞 Yansımalı Ayna' : '🖌️ Serbest Çizim'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: HalpTheme.textDark,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _isReadyToComplete
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFFF3C4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isReadyToComplete
                        ? HalpTheme.leafGreen
                        : HalpTheme.sunnyOrange,
                    width: 2,
                  ),
                ),
                child: Text(
                  '%$_progressPercent',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: HalpTheme.textDark,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _soundBtn(),
            ],
          ),
          const SizedBox(height: 8),
          HalpSpeechBar(
            message: _speechText,
            mood: _halpMood,
            accentColor: HalpTheme.coralPink,
            onGuideTap: () => HalpGuideDialog.show(context, 'boyama'),
          ),
          const SizedBox(height: 8),
          // Araç Çubuğu
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (_activeTemplate != null)
                  _toolBtn('🪣 Kova', _BoyamaTool.bucket),
                _toolBtn('🖌️ Fırça', _BoyamaTool.brush),
                _toolBtn('⭐ Çıkartma', _BoyamaTool.sticker),
                _toolBtn('🧽 Silgi', _BoyamaTool.eraser),
                const SizedBox(width: 6),
                _actionChip('↩️ Geri Al', _undo),
                const SizedBox(width: 6),
                _actionChip('🗑️ Temizle', () {
                  _audio.playTap();
                  _openPage(_activeTemplate, mirror: _mirrorMode);
                }),
              ],
            ),
          ),
          if (_tool == _BoyamaTool.sticker) ...[
            const SizedBox(height: 6),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _stickers.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, idx) {
                  final em = _stickers[idx];
                  final sel = em == _activeSticker;
                  return InkWell(
                    onTap: () {
                      _audio.playTap();
                      setState(() => _activeSticker = em);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: sel ? const Color(0xFFFFF3C4) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: sel
                              ? HalpTheme.sunnyOrange
                              : HalpTheme.borderWarm,
                          width: sel ? 2.5 : 1.8,
                        ),
                      ),
                      child: Text(em, style: const TextStyle(fontSize: 24)),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 8),
          // Çizim / Boyama Tuvali
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: _cw / _ch,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = Size(constraints.maxWidth, constraints.maxHeight);
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border:
                            Border.all(color: HalpTheme.coralPink, width: 3.5),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1F000000),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: GestureDetector(
                          onTapUp: (d) => _handleTap(d.localPosition, size),
                          onPanStart: (d) =>
                              _handlePanStart(d.localPosition, size),
                          onPanUpdate: (d) =>
                              _handlePanUpdate(d.localPosition, size),
                          child: CustomPaint(
                            size: size,
                            painter: _BoyamaCanvasPainter(
                              shapes: _shapes,
                              strokes: _strokes,
                              stickers: _stickersPlaced,
                              mirrorMode: _mirrorMode,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // 12 Renk Paleti
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _palette.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final entry = _palette[idx];
                final sel = entry.value == _activeColor;
                return InkWell(
                  onTap: () {
                    _audio.playTap();
                    setState(() {
                      _activeColor = entry.value;
                      if (_tool == _BoyamaTool.eraser) {
                        _tool = _BoyamaTool.brush;
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: entry.value,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: sel ? HalpTheme.textDark : Colors.grey.shade400,
                        width: sel ? 4 : 2,
                      ),
                      boxShadow: sel
                          ? const [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: sel
                        ? Icon(
                            Icons.check,
                            size: 20,
                            color: entry.value.computeLuminance() > 0.65
                                ? HalpTheme.textDark
                                : Colors.white,
                          )
                        : null,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _finishPainting,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isReadyToComplete
                    ? HalpTheme.leafGreen
                    : HalpTheme.sunnyOrange,
                foregroundColor: Colors.white,
              ),
              icon: const Text('⭐', style: TextStyle(fontSize: 20)),
              label: Text(
                _isReadyToComplete
                    ? 'Resmi Tamamladım! Yıldız Kap!'
                    : 'Resmi Tamamladım (%$_progressPercent / %60)',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolBtn(String label, _BoyamaTool tool) {
    final sel = _tool == tool;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () {
          _audio.playTap();
          setState(() {
            _tool = tool;
            if (tool == _BoyamaTool.bucket) {
              _speechText = 'Renk seç ve resmin parçalarına dokunarak boya!';
            } else if (tool == _BoyamaTool.brush) {
              _speechText = 'Parmağınla özgürce çizim yap!';
            } else if (tool == _BoyamaTool.sticker) {
              _speechText = 'Bir çıkartma seç ve resme dokunup yapıştır!';
            } else {
              _speechText = 'Silgiyle fırça çizimlerini silebilirsin!';
            }
          });
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: sel ? HalpTheme.coralPink : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: sel ? HalpTheme.coralPink : HalpTheme.borderWarm,
              width: 2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
              color: sel ? Colors.white : HalpTheme.textDark,
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5C87B), width: 2),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 13,
            color: HalpTheme.textDark,
          ),
        ),
      ),
    );
  }

  Widget _circleBtn(String emoji, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 50,
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: HalpTheme.borderWarm, width: 2),
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 21)),
      ),
    );
  }

  Widget _starPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3C4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF4C45D), width: 2),
      ),
      child: Text(
        '★ ${_storage.starBalance}',
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: Color(0xFF8A4B00),
          fontSize: 15,
        ),
      ),
    );
  }

  Widget _soundBtn() {
    return ValueListenableBuilder<bool>(
      valueListenable: _audio.soundEnabled,
      builder: (context, enabled, _) {
        return _circleBtn(enabled ? '🔊' : '🔇', () {
          final next = _audio.toggleEnabled();
          _storage.setSoundEnabled(next);
        });
      },
    );
  }
}

class _BoyamaCanvasPainter extends CustomPainter {
  final List<_VectorShape> shapes;
  final List<_BrushStroke> strokes;
  final List<_StickerStamp> stickers;
  final bool mirrorMode;

  _BoyamaCanvasPainter({
    required this.shapes,
    required this.strokes,
    required this.stickers,
    required this.mirrorMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 640.0;
    final sy = size.height / 480.0;
    canvas.save();
    canvas.scale(sx, sy);

    // 1. Beyaz zemin
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 640, 480),
      Paint()..color = Colors.white,
    );

    // 2. Vektör şablon şekilleri
    for (final s in shapes) {
      if (s.currentFill != Colors.transparent) {
        canvas.drawPath(
          s.path,
          Paint()
            ..color = s.currentFill
            ..style = PaintingStyle.fill,
        );
      }
      if (s.strokeColor != null && s.strokeWidth > 0) {
        canvas.drawPath(
          s.path,
          Paint()
            ..color = s.strokeColor!
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.strokeWidth
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }

    // 3. Ayna modu orta çizgisi
    if (mirrorMode) {
      final linePaint = Paint()
        ..color = const Color(0x889775FA)
        ..strokeWidth = 3;
      for (double y = 0; y < 480; y += 20) {
        canvas.drawLine(Offset(320, y), Offset(320, y + 10), linePaint);
      }
    }

    // 4. Fırça & Silgi katmanı (silgi sadece fırça çizimlerini siler!)
    if (strokes.isNotEmpty) {
      canvas.saveLayer(const Rect.fromLTWH(0, 0, 640, 480), Paint());
      for (final st in strokes) {
        final p = Paint()
          ..color = st.isEraser ? Colors.transparent : st.color
          ..blendMode = st.isEraser ? BlendMode.clear : BlendMode.srcOver
          ..strokeWidth = st.width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;

        _drawStrokePoints(canvas, st.points, p, st.width / 2);
        if (st.mirror) {
          final mirrored =
              st.points.map((pt) => Offset(640 - pt.dx, pt.dy)).toList();
          _drawStrokePoints(canvas, mirrored, p, st.width / 2);
        }
      }
      canvas.restore();
    }

    // 5. Çıkartmalar
    for (final sticker in stickers) {
      _drawEmoji(canvas, sticker.emoji, sticker.pos);
      if (sticker.mirror) {
        _drawEmoji(canvas, sticker.emoji, Offset(640 - sticker.pos.dx, sticker.pos.dy));
      }
    }

    canvas.restore();
  }

  void _drawStrokePoints(
      Canvas canvas, List<Offset> pts, Paint strokePaint, double radius) {
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      final dot = Paint()
        ..color = strokePaint.color
        ..blendMode = strokePaint.blendMode;
      canvas.drawCircle(pts.first, radius, dot);
      return;
    }
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(path, strokePaint);
  }

  void _drawEmoji(Canvas canvas, String emoji, Offset pos) {
    final tp = TextPainter(
      text: TextSpan(text: emoji, style: const TextStyle(fontSize: 48)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _BoyamaCanvasPainter oldDelegate) => true;
}
