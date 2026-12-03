import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:xml/xml.dart';
import '../../services/audio_service.dart';
import '../../services/data_loader.dart';
import '../../services/storage_service.dart';
import '../../theme/halp_theme.dart';
import '../../widgets/halp_game_ui.dart';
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
  final String type;
  final int? regionIdx;
  final Color? oldColor;

  const _UndoEntry({required this.type, this.regionIdx, this.oldColor});
}

enum _BoyamaTool { bucket, brush, sticker, eraser }

/// 2. Oyun — Boyama ve Çizim Defteri (Geniş Tam Ekran Vektör Boyama + Serbest & Ayna Çizim)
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
    final shapes =
        template != null ? _parseSvgShapes(template.svg) : <_VectorShape>[];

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
          ? 'Yansımalı Ayna açık! Bir tarafa çiz, diğer tarafta aynısı hemen oluşsun!'
          : (template != null
              ? 'Renk seç ve resmin en az %60’ını boyayıp yıldız kap!'
              : 'Özgürce çizim yap ve çıkartmalar yapıştır!');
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
          if (d.isNotEmpty) path = parseSvgPathData(d);
        }

        if (path == null) continue;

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

  int get _templateColorableCount => _shapes.where((s) => s.colorable).length;

  int get _templateColoredCount => _shapes
      .where((s) => s.colorable && s.currentFill != const Color(0xFFFFFFFF))
      .length;

  int get _nonEraserStrokeCount => _strokes.where((s) => !s.isEraser).length;

  int get _progressPercent {
    if (_activeTemplate != null) {
      final total = _templateColorableCount;
      if (total == 0) return 0;
      final extra =
          (_nonEraserStrokeCount * 0.4 + _stickersPlaced.length * 0.8).floor();
      final effective = (_templateColoredCount + extra).clamp(0, total);
      return ((effective / total) * 100).round();
    } else {
      final score = _nonEraserStrokeCount + _stickersPlaced.length * 2;
      return ((score / 6.0) * 100).round().clamp(0, 100);
    }
  }

  bool get _isReadyToComplete {
    if (_activeTemplate != null) return _progressPercent >= 60;
    return _nonEraserStrokeCount >= 6 || _stickersPlaced.length >= 3;
  }

  Offset _toCanvasPoint(Offset localPos, Size size) {
    return Offset(
      (localPos.dx / size.width) * _cw,
      (localPos.dy / size.height) * _ch,
    );
  }

  void _handleTap(Offset localPos, Size size) {
    final pt = _toCanvasPoint(localPos, size);
    if (_tool == _BoyamaTool.bucket && _activeTemplate != null) {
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
          setState(() => s.currentFill = _activeColor);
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
    setState(() => _strokes.last.points.add(pt));
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _audio.playTap();
    final last = _undoStack.removeLast();
    setState(() {
      if (last.type == 'region' &&
          last.regionIdx != null &&
          last.oldColor != null) {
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
          body: HalpBackdrop(
            topColor: const Color(0xFFFFE4F0),
            bottomColor: const Color(0xFFFFFBF2),
            child: SafeArea(
              child: _inCanvas ? _buildCanvasView() : _buildGalleryView(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGalleryView() {
    final templates = _loader.boyamaTemplates;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                  child: Row(
                    children: [
                      HalpIconCircleBtn(
                        icon: Icons.arrow_back_rounded,
                        onTap: () {
                          _audio.playTap();
                          Navigator.of(context).pop();
                        },
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Boyama ve Çizim Defteri',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: HalpTheme.textDark,
                          ),
                        ),
                      ),
                      HalpStarBadge(stars: _storage.starBalance),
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
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                                color:
                                    HalpTheme.coralPink.withValues(alpha: 0.45),
                                width: 2.5),
                          ),
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              HalpToyButton(
                                label: 'Serbest Çizim',
                                icon: Icons.brush_rounded,
                                color: HalpTheme.coralPink,
                                height: 50,
                                onTap: () {
                                  _audio.playTap();
                                  _openPage(null, mirror: false);
                                },
                              ),
                              HalpToyButton(
                                label: 'Yansımalı Ayna Çizim',
                                icon: Icons.flip_rounded,
                                color: HalpTheme.lavender,
                                height: 50,
                                onTap: () {
                                  _audio.playTap();
                                  _openPage(null, mirror: true);
                                },
                              ),
                              HalpToyButton(
                                label: 'Nasıl Oynanır?',
                                icon: Icons.help_outline_rounded,
                                color: HalpTheme.sunnyYellow,
                                textColor: const Color(0xFF78350F),
                                height: 50,
                                onTap: () =>
                                    HalpGuideDialog.show(context, 'boyama'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '20 Boyama Sayfası (${_storage.boyamaCompleted.length}/20 Tamamlandı)',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: HalpTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: templates.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isWide ? 4 : 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.05,
                          ),
                          itemBuilder: (context, idx) {
                            final tpl = templates[idx];
                            final done =
                                _storage.boyamaCompleted.contains(tpl.id);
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
                                    width: done ? 3 : 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x14000000),
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: Stack(
                                        children: [
                                          Positioned.fill(
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(14),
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
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2),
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
                                      tpl.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13.5,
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildCanvasView() {
    return LayoutBuilder(
      builder: (context, outerBox) {
        final isWide = outerBox.maxWidth >= 740;
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Column(
            children: [
              // Üst Bar
              Row(
                children: [
                  HalpIconCircleBtn(
                    icon: Icons.collections_rounded,
                    iconColor: HalpTheme.coralPink,
                    tooltip: 'Sayfalara Dön',
                    size: 44,
                    onTap: () {
                      _audio.stopVoice();
                      _audio.playTap();
                      setState(() => _inCanvas = false);
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _activeTemplate != null
                          ? _activeTemplate!.name
                          : (_mirrorMode ? 'Yansımalı Ayna' : 'Serbest Çizim'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: HalpTheme.textDark,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
                      '%$_progressPercent Boyandı',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: HalpTheme.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _soundBtn(),
                ],
              ),
              const SizedBox(height: 6),
              HalpSpeechBar(
                message: _speechText,
                mood: _halpMood,
                accentColor: HalpTheme.coralPink,
                onGuideTap: () => HalpGuideDialog.show(context, 'boyama'),
              ),
              const SizedBox(height: 8),

              // Geniş Ekranda: Sol Büyük Tuval + Sağ Araç & Renk Paneli!
              Expanded(
                child: isWide
                    ? Row(
                        children: [
                          Expanded(child: _buildBigCanvas()),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 250,
                            child: _buildWideSidePanel(),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          _buildCompactToolRow(),
                          if (_tool == _BoyamaTool.sticker) ...[
                            const SizedBox(height: 6),
                            _buildStickerStrip(),
                          ],
                          const SizedBox(height: 6),
                          Expanded(child: _buildBigCanvas()),
                          const SizedBox(height: 8),
                          _buildColorRow(),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: HalpToyButton(
                              label: _isReadyToComplete
                                  ? 'Resmi Tamamladım! Yıldız Kap!'
                                  : 'Tamamla (%$_progressPercent / %60)',
                              icon: Icons.star_rounded,
                              color: _isReadyToComplete
                                  ? HalpTheme.leafGreen
                                  : HalpTheme.sunnyOrange,
                              height: 48,
                              onTap: _finishPainting,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWideSidePanel() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: HalpTheme.coralPink.withValues(alpha: 0.45), width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Araçlar',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              color: HalpTheme.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (_activeTemplate != null)
                _toolChip('Kova', Icons.format_color_fill_rounded, _BoyamaTool.bucket),
              _toolChip('Fırça', Icons.brush_rounded, _BoyamaTool.brush),
              _toolChip('Çıkartma', Icons.auto_awesome_rounded, _BoyamaTool.sticker),
              _toolChip('Silgi', Icons.cleaning_services_rounded, _BoyamaTool.eraser),
            ],
          ),
          if (_tool == _BoyamaTool.sticker) ...[
            const SizedBox(height: 8),
            _buildStickerStrip(),
          ],
          const SizedBox(height: 10),
          const Text(
            'Renkler',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              color: HalpTheme.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _palette.map((e) => _colorDot(e.value, 42)).toList(),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: HalpToyButton(
                  label: 'Geri Al',
                  icon: Icons.undo_rounded,
                  color: const Color(0xFFFFF3C4),
                  textColor: HalpTheme.textDark,
                  height: 44,
                  fontSize: 13,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  onTap: _undo,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: HalpToyButton(
                  label: 'Temizle',
                  icon: Icons.delete_outline_rounded,
                  color: const Color(0xFFFEE2E2),
                  textColor: const Color(0xFF991B1B),
                  height: 44,
                  fontSize: 13,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  onTap: () {
                    _audio.playTap();
                    _openPage(_activeTemplate, mirror: _mirrorMode);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          HalpToyButton(
            label: _isReadyToComplete
                ? 'Tamamladım!'
                : 'Tamamla (%$_progressPercent)',
            icon: Icons.star_rounded,
            color: _isReadyToComplete
                ? HalpTheme.leafGreen
                : HalpTheme.sunnyOrange,
            height: 50,
            onTap: _finishPainting,
          ),
        ],
      ),
    );
  }

  Widget _buildBigCanvas() {
    return LayoutBuilder(
      builder: (context, box) {
        final aspect = _cw / _ch;
        double w = box.maxWidth;
        double h = w / aspect;
        if (h > box.maxHeight) {
          h = box.maxHeight;
          w = h * aspect;
        }
        final size = Size(w, h);
        return Center(
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: HalpTheme.coralPink, width: 4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: GestureDetector(
                onTapUp: (d) => _handleTap(d.localPosition, size),
                onPanStart: (d) => _handlePanStart(d.localPosition, size),
                onPanUpdate: (d) => _handlePanUpdate(d.localPosition, size),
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
          ),
        );
      },
    );
  }

  Widget _buildCompactToolRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          if (_activeTemplate != null)
            _toolChip('Kova', Icons.format_color_fill_rounded, _BoyamaTool.bucket),
          const SizedBox(width: 6),
          _toolChip('Fırça', Icons.brush_rounded, _BoyamaTool.brush),
          const SizedBox(width: 6),
          _toolChip('Çıkartma', Icons.auto_awesome_rounded, _BoyamaTool.sticker),
          const SizedBox(width: 6),
          _toolChip('Silgi', Icons.cleaning_services_rounded, _BoyamaTool.eraser),
          const SizedBox(width: 6),
          HalpIconCircleBtn(
            icon: Icons.undo_rounded,
            size: 40,
            onTap: _undo,
          ),
          const SizedBox(width: 6),
          HalpIconCircleBtn(
            icon: Icons.delete_outline_rounded,
            iconColor: Colors.redAccent,
            size: 40,
            onTap: () {
              _audio.playTap();
              _openPage(_activeTemplate, mirror: _mirrorMode);
            },
          ),
        ],
      ),
    );
  }

  Widget _toolChip(String label, IconData icon, _BoyamaTool tool) {
    final sel = _tool == tool;
    return InkWell(
      onTap: () {
        _audio.playTap();
        setState(() {
          _tool = tool;
          if (tool == _BoyamaTool.bucket) {
            _speechText = 'Renk seç ve resmin parçalarına dokunarak boya!';
          } else if (tool == _BoyamaTool.brush) {
            _speechText = 'Özgürce çizim yap!';
          } else if (tool == _BoyamaTool.sticker) {
            _speechText = 'Bir çıkartma seç ve resme dokunup yapıştır!';
          } else {
            _speechText = 'Silgiyle fırça çizimlerini silebilirsin!';
          }
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? HalpTheme.coralPink : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: sel ? HalpTheme.coralPink : HalpTheme.borderWarm,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: sel ? Colors.white : HalpTheme.textDark),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 12.5,
                color: sel ? Colors.white : HalpTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickerStrip() {
    return SizedBox(
      height: 44,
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
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sel ? const Color(0xFFFFF3C4) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: sel ? HalpTheme.sunnyOrange : HalpTheme.borderWarm,
                  width: sel ? 2.5 : 1.8,
                ),
              ),
              child: Text(em, style: const TextStyle(fontSize: 22)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildColorRow() {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _palette.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, idx) => _colorDot(_palette[idx].value, 42),
      ),
    );
  }

  Widget _colorDot(Color color, double size) {
    final sel = color == _activeColor;
    return InkWell(
      onTap: () {
        _audio.playTap();
        setState(() {
          _activeColor = color;
          if (_tool == _BoyamaTool.eraser) _tool = _BoyamaTool.brush;
        });
      },
      borderRadius: BorderRadius.circular(size / 2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: sel ? HalpTheme.textDark : Colors.grey.shade400,
            width: sel ? 4 : 2,
          ),
        ),
        child: sel
            ? Icon(
                Icons.check_rounded,
                size: 20,
                color: color.computeLuminance() > 0.65
                    ? HalpTheme.textDark
                    : Colors.white,
              )
            : null,
      ),
    );
  }

  Widget _soundBtn() {
    return ValueListenableBuilder<bool>(
      valueListenable: _audio.soundEnabled,
      builder: (context, enabled, _) => HalpIconCircleBtn(
        icon: enabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
        iconColor: enabled ? HalpTheme.mintGreen : Colors.redAccent,
        size: 44,
        onTap: () {
          final next = _audio.toggleEnabled();
          _storage.setSoundEnabled(next);
        },
      ),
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

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 640, 480),
      Paint()..color = Colors.white,
    );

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

    if (mirrorMode) {
      final linePaint = Paint()
        ..color = const Color(0x889775FA)
        ..strokeWidth = 3;
      for (double y = 0; y < 480; y += 20) {
        canvas.drawLine(Offset(320, y), Offset(320, y + 10), linePaint);
      }
    }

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

    for (final sticker in stickers) {
      _drawEmoji(canvas, sticker.emoji, sticker.pos);
      if (sticker.mirror) {
        _drawEmoji(
            canvas, sticker.emoji, Offset(640 - sticker.pos.dx, sticker.pos.dy));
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
