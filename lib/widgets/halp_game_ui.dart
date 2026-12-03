import 'package:flutter/material.dart';
import '../theme/halp_theme.dart';

/// Canlı pastel gökyüzü, yumuşak bulutlar ve güneşli çocuk oyunu arka planı
class HalpBackdrop extends StatelessWidget {
  final Widget child;
  final Color topColor;
  final Color bottomColor;

  const HalpBackdrop({
    super.key,
    required this.child,
    this.topColor = const Color(0xFFDFF4FF),
    this.bottomColor = const Color(0xFFFFF9EC),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _SkyDecorPainter()),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _SkyDecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.55);
    // Sol üst bulut
    _drawCloud(canvas, Offset(size.width * 0.14, 52), 34, cloudPaint);
    // Sağ üst bulut
    _drawCloud(canvas, Offset(size.width * 0.86, 76), 28, cloudPaint);
    // Alt yumuşak tepe silueti
    final hillPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height - 54)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height - 96,
        size.width * 0.55,
        size.height - 56,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height - 22,
        size.width,
        size.height - 68,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      hillPath,
      Paint()..color = const Color(0xFFDCFCE7).withValues(alpha: 0.55),
    );
  }

  void _drawCloud(Canvas canvas, Offset c, double r, Paint p) {
    canvas.drawCircle(c, r, p);
    canvas.drawCircle(Offset(c.dx - r * 0.85, c.dy + r * 0.25), r * 0.7, p);
    canvas.drawCircle(Offset(c.dx + r * 0.85, c.dy + r * 0.22), r * 0.72, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 3B Oyuncak Hisli, Basınca Aşağı İnen Parlak Oyun Butonu
class HalpToyButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final Color? textColor;
  final VoidCallback? onTap;
  final double height;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  const HalpToyButton({
    super.key,
    required this.label,
    this.icon,
    required this.color,
    this.textColor,
    required this.onTap,
    this.height = 50,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.fontSize = 15,
  });

  @override
  State<HalpToyButton> createState() => _HalpToyButtonState();
}

class _HalpToyButtonState extends State<HalpToyButton> {
  bool _pressed = false;

  Color _darken(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    final baseColor = disabled ? Colors.grey.shade300 : widget.color;
    final shadowColor = _darken(baseColor, 0.16);
    final fg = widget.textColor ??
        (baseColor.computeLuminance() > 0.65 ? HalpTheme.textDark : Colors.white);

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: disabled
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        height: widget.height,
        transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.45),
            width: 2,
          ),
          boxShadow: _pressed
              ? [BoxShadow(color: shadowColor, offset: const Offset(0, 1))]
              : [
                  BoxShadow(color: shadowColor, offset: const Offset(0, 4)),
                  BoxShadow(
                    color: shadowColor.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: fg, size: widget.fontSize + 5),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Parlak, Net Vektör İkonlu Üst Bar Tuşu (Windows/Android/iOS her yerde net görünür)
class HalpIconCircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback? onTap;
  final String? tooltip;
  final double size;

  const HalpIconCircleBtn({
    super.key,
    required this.icon,
    this.color = Colors.white,
    this.iconColor = HalpTheme.textDark,
    required this.onTap,
    this.tooltip,
    this.size = 46,
  });

  @override
  Widget build(BuildContext context) {
    final btn = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color == Colors.white
                ? const Color(0xFFDDE5F0)
                : Colors.white.withValues(alpha: 0.6),
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1C1E293B),
              offset: Offset(0, 3),
              blurRadius: 5,
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: size * 0.54),
      ),
    );
    if (tooltip != null) return Tooltip(message: tooltip!, child: btn);
    return btn;
  }
}

/// Parlak Altın Yıldız Cüzdan Rozeti
class HalpStarBadge extends StatelessWidget {
  final int stars;
  final bool showLabel;

  const HalpStarBadge({
    super.key,
    required this.stars,
    this.showLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF5CC), Color(0xFFFFE07A)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE59E00), width: 2.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28D97706),
            offset: Offset(0, 3),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFD97706), size: 24),
          const SizedBox(width: 4),
          Text(
            showLabel ? '$stars Yıldız' : '$stars',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF78350F),
            ),
          ),
        ],
      ),
    );
  }
}
