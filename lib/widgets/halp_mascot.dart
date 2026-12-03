import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../data/costumes_data.dart';
import '../services/storage_service.dart';

enum HalpMood { mutlu, sevinc, merakli }

/// Halp Resmi Maskotu — 10 Temiz Kostüm (v56) + Gerçek Parlama & Yıldız Işıltısı
class HalpMascotWidget extends StatefulWidget {
  final double size;
  final HalpMood mood;
  final bool faceOnly;
  final Map<String, String>? overrideEquipped;
  final Map<String, UpgradeLevel>? overrideUpgrades;

  const HalpMascotWidget({
    super.key,
    this.size = 110,
    this.mood = HalpMood.mutlu,
    this.faceOnly = false,
    this.overrideEquipped,
    this.overrideUpgrades,
  });

  @override
  State<HalpMascotWidget> createState() => _HalpMascotWidgetState();
}

class _HalpMascotWidgetState extends State<HalpMascotWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: HalpStorageService.instance,
      builder: (context, _) {
        final store = HalpStorageService.instance;
        final eq = widget.overrideEquipped ?? store.equipped;
        final ups = widget.overrideUpgrades ?? store.upgrades;

        int maxPlus = 0;
        int maxIsilti = 0;
        for (final id in eq.values) {
          if (id.endsWith('_klasik')) continue;
          final u = ups[id] ?? const UpgradeLevel();
          if (u.plus > maxPlus) maxPlus = u.plus;
          if (u.isilti > maxIsilti) maxIsilti = u.isilti;
        }

        final svgString = widget.faceOnly
            ? _buildFaceSvg(widget.mood, eq)
            : _buildFullSvg(widget.mood, eq);

        final hasGlow = !widget.faceOnly && (maxIsilti > 0 || maxPlus >= 3);
        final glowColor = _glowColor(maxPlus, maxIsilti);

        final svgWidget = SvgPicture.string(
          svgString,
          width: widget.size,
          height: widget.faceOnly ? widget.size : widget.size * 1.12,
          fit: BoxFit.contain,
        );

        if (!hasGlow) return svgWidget;

        return AnimatedBuilder(
          animation: _pulseCtrl,
          builder: (context, child) {
            final t = _pulseCtrl.value;
            final alpha = (0.18 + maxIsilti * 0.06 + t * 0.14).clamp(0.1, 0.55);
            final blur = 12.0 + maxIsilti * 5.0 + t * 8.0;
            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: widget.size * 0.72,
                  height: widget.size * 0.85,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: glowColor.withValues(alpha: alpha),
                        blurRadius: blur,
                        spreadRadius: 2 + maxIsilti * 1.5,
                      ),
                    ],
                  ),
                ),
                child!,
                if (maxIsilti > 0)
                  ..._buildSparkles(widget.size, maxIsilti, glowColor, t),
              ],
            );
          },
          child: svgWidget,
        );
      },
    );
  }

  Color _glowColor(int maxPlus, int maxIsilti) {
    if (maxIsilti >= 5) return const Color(0xFFF43F5E);
    if (maxIsilti == 4) return const Color(0xFF10B981);
    if (maxIsilti == 3) return const Color(0xFFF59E0B);
    if (maxIsilti == 2) return const Color(0xFFA855F7);
    if (maxIsilti == 1) return const Color(0xFF38BDF8);
    if (maxPlus >= 7) return const Color(0xFFFACC15);
    return const Color(0xFF60A5FA);
  }

  List<Widget> _buildSparkles(
      double size, int isilti, Color color, double animVal) {
    final count = (2 + isilti).clamp(2, 6);
    final widgets = <Widget>[];
    for (int i = 0; i < count; i++) {
      final angle = (i / count) * 2 * pi + animVal * 0.6;
      final rx = size * 0.42 * cos(angle);
      final ry = size * 0.42 * sin(angle) - animVal * 6;
      final opacity = (0.35 + 0.65 * sin((animVal + i * 0.25) * pi).abs())
          .clamp(0.2, 1.0);
      widgets.add(
        Transform.translate(
          offset: Offset(rx, ry),
          child: Opacity(
            opacity: opacity,
            child: Icon(
              Icons.auto_awesome,
              size: 11.0 + isilti * 1.4,
              color: i.isEven ? const Color(0xFFFDE047) : color,
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  // =========================================================================
  // TEMİZLENMİŞ v56 HALP SVG KATMANLARI (10 Set × 6 Yuva)
  // =========================================================================

  String _ustArkaSvg(String id) {
    switch (id) {
      case 'ust_kahraman':
        return '<path d="M30 78C14 88 10 112 16 128C28 132 42 126 52 120L84 120C96 126 106 126 108 112C106 96 96 84 86 78Z" fill="#E63946" stroke="#8C1722" stroke-width="2.6" stroke-linejoin="round"/>';
      case 'ust_muhafiz':
        return '<path d="M31 80C18 90 15 112 20 126C32 129 44 124 54 119H82C92 124 102 124 104 112C102 96 93 85 84 80Z" fill="#1D4ED8" stroke="#1E3A8A" stroke-width="2.4" stroke-linejoin="round"/>';
      case 'ust_savasci':
        return '<path d="M29 79C14 91 12 114 19 128C32 130 46 124 56 120H82C94 125 104 125 106 112C104 94 94 84 85 79Z" fill="#B91C1C" stroke="#7F1D1D" stroke-width="2.5" stroke-linejoin="round"/>';
      case 'ust_gokbilimci':
        return '<path d="M30 80C16 92 14 114 21 127C35 130 48 123 60 120H80C92 124 102 123 103 111C101 95 92 84 84 80Z" fill="#312E81" stroke="#1E1B4B" stroke-width="2.4" stroke-linejoin="round"/>';
      case 'ust_ejder':
        return '<g><path d="M34 86L8 64L16 90L8 106L34 108Z" fill="#7C3AED" stroke="#4C1D95" stroke-width="2.4" stroke-linejoin="round"/><path d="M88 86L114 64L106 90L114 106L88 108Z" fill="#7C3AED" stroke="#4C1D95" stroke-width="2.4" stroke-linejoin="round"/><path d="M32 94L15 84L18 98Z" fill="#FACC15"/><path d="M90 94L107 84L104 98Z" fill="#FACC15"/></g>';
      default:
        return '';
    }
  }

  String _pantolonSvg(String id) {
    if (id == 'pantolon_millitakim') {
      return '<g><rect x="40" y="108" width="18" height="16" rx="4" fill="#FFFFFF" stroke="#B91C1C" stroke-width="2.3"/><rect x="64" y="108" width="18" height="16" rx="4" fill="#FFFFFF" stroke="#B91C1C" stroke-width="2.3"/><rect x="39" y="106" width="44" height="8" rx="3" fill="#DC2626" stroke="#991B1B" stroke-width="2"/><rect x="42" y="122" width="13" height="8" rx="3" fill="#FFE0C2" stroke="#5A3E2B" stroke-width="1.6"/><rect x="67" y="122" width="13" height="8" rx="3" fill="#FFE0C2" stroke="#5A3E2B" stroke-width="1.6"/></g>';
    }
    const styles = <String, List<String>>{
      'pantolon_klasik': ['#3B4D6B', '#1E293B', '#64748B'],
      'pantolon_kasif': ['#8D6E4C', '#5C4327', '#C49A6C'],
      'pantolon_kaptan': ['#1E3A5F', '#0F172A', '#F59E0B'],
      'pantolon_uzay': ['#E2E8F0', '#475569', '#38BDF8'],
      'pantolon_gokbilimci': ['#312E81', '#1E1B4B', '#C084FC'],
      'pantolon_muhafiz': ['#94A3B8', '#334155', '#E2E8F0'],
      'pantolon_savasci': ['#7F1D1D', '#450A0A', '#FACC15'],
      'pantolon_kahraman': ['#2563EB', '#1E3A8A', '#FACC15'],
      'pantolon_ejder': ['#5B21B6', '#3B0764', '#F59E0B'],
    };
    final c = styles[id] ?? styles['pantolon_klasik']!;
    return '<g><rect x="40" y="110" width="17" height="20" rx="6" fill="${c[0]}" stroke="${c[1]}" stroke-width="2.5"/><rect x="65" y="110" width="17" height="20" rx="6" fill="${c[0]}" stroke="${c[1]}" stroke-width="2.5"/><rect x="39" y="106" width="44" height="10" rx="4" fill="${c[0]}" stroke="${c[1]}" stroke-width="2.4"/><rect x="44" y="116" width="9" height="4" rx="2" fill="${c[2]}"/><rect x="69" y="116" width="9" height="4" rx="2" fill="${c[2]}"/></g>';
  }

  String _ayakkabiSvg(String id) {
    if (id == 'ayakkabi_ejder') {
      return '<g><path d="M35 129C35 124 41 122 50 122H57V135H36C34 135 35 132 35 129Z" fill="#F59E0B" stroke="#92400E" stroke-width="2.4" stroke-linejoin="round"/><path d="M65 122H72C81 122 87 124 87 129C87 132 88 135 86 135H65V122Z" fill="#F59E0B" stroke="#92400E" stroke-width="2.4" stroke-linejoin="round"/><path d="M34 127L26 121L30 130Z" fill="#FEF08A" stroke="#B45309" stroke-width="1.5"/><path d="M88 127L96 121L92 130Z" fill="#FEF08A" stroke="#B45309" stroke-width="1.5"/></g>';
    }
    const styles = <String, List<String>>{
      'ayakkabi_klasik': ['#EF4444', '#991B1B', '#FFFFFF'],
      'ayakkabi_kasif': ['#78350F', '#451A03', '#D97706'],
      'ayakkabi_millitakim': ['#DC2626', '#7F1D1D', '#FFFFFF'],
      'ayakkabi_kaptan': ['#451A03', '#1C1917', '#FACC15'],
      'ayakkabi_uzay': ['#38BDF8', '#0369A1', '#FFFFFF'],
      'ayakkabi_gokbilimci': ['#4338CA', '#1E1B4B', '#FDE047'],
      'ayakkabi_muhafiz': ['#CBD5E1', '#334155', '#64748B'],
      'ayakkabi_savasci': ['#D97706', '#78350F', '#FEF08A'],
      'ayakkabi_kahraman': ['#DC2626', '#7F1D1D', '#FACC15'],
    };
    final s = styles[id] ?? styles['ayakkabi_klasik']!;
    return '<g><path d="M35 129C35 124 41 122 50 122H57V135H36C34 135 35 132 35 129Z" fill="${s[0]}" stroke="${s[1]}" stroke-width="2.4" stroke-linejoin="round"/><path d="M65 122H72C81 122 87 124 87 129C87 132 88 135 86 135H65V122Z" fill="${s[0]}" stroke="${s[1]}" stroke-width="2.4" stroke-linejoin="round"/><rect x="36" y="132" width="21" height="3.5" rx="1.6" fill="${s[2]}"/><rect x="65" y="132" width="21" height="3.5" rx="1.6" fill="${s[2]}"/></g>';
  }

  String _ustGovdeSvg(String id) {
    if (id == 'ust_millitakim') {
      return '<g><path d="M33 85C35 77 45 74 61 74C77 74 86 78 89 87L91 108C91 112 86 114 80 114H41C35 114 31 111 31 107L33 85Z" fill="#DC2626" stroke="#881337" stroke-width="2.8" stroke-linejoin="round"/><rect x="32" y="88" width="58" height="12" fill="#FFFFFF" opacity="0.96"/><circle cx="57" cy="94" r="4.2" fill="#DC2626"/><circle cx="58.6" cy="94" r="3.3" fill="#FFFFFF"/><polygon points="65,91.4 65.9,93.2 67.8,93.4 66.4,94.6 66.8,96.4 65,95.4 63.2,96.4 63.6,94.6 62.2,93.4 64.1,93.2" fill="#DC2626"/><path d="M35 85C27 89 24 98 28 104C32 107 38 104 41 99L43 90" fill="#DC2626" stroke="#881337" stroke-width="2.4" stroke-linejoin="round"/><path d="M87 85C95 89 98 98 94 104C90 107 84 104 81 99L79 90" fill="#DC2626" stroke="#881337" stroke-width="2.4" stroke-linejoin="round"/><path d="M27 101C26 105 27 109 30 111" stroke="#FFE0C2" stroke-width="6.5" stroke-linecap="round"/><path d="M95 101C96 105 95 109 92 111" stroke="#FFE0C2" stroke-width="6.5" stroke-linecap="round"/><path d="M52 76Q61 83 70 76" fill="none" stroke="#FFFFFF" stroke-width="2.4" stroke-linecap="round"/></g>';
    }
    if (id == 'ust_klasik') {
      return '<g><path d="M29 84C24 76 28 66 37 66H85C92 66 95 76 89 84Z" fill="#46505E" stroke="#2B313C" stroke-width="2.6" stroke-linejoin="round"/><path d="M33 85C35 77 45 74 61 74C77 74 86 78 89 87L91 108C91 112 86 114 80 114H41C35 114 31 111 31 107L33 85Z" fill="#4B5563" stroke="#2B313C" stroke-width="2.8" stroke-linejoin="round"/><path d="M35 85C25 90 22 103 27 110C31 114 39 112 42 106L44 92" fill="#46505E" stroke="#2B313C" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/><path d="M87 85C97 90 100 103 95 110C91 114 83 112 80 106L78 92" fill="#46505E" stroke="#2B313C" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/><rect x="57.5" y="76" width="7" height="6" rx="1.6" fill="#CBD5E1" stroke="#2B313C" stroke-width="1.6"/><line x1="61" y1="84" x2="61" y2="112" stroke="#B4BFCF" stroke-width="3.4" stroke-dasharray="3.2 2.4"/><rect x="40" y="96" width="7" height="10" rx="2" fill="#64748B" stroke="#2B313C" stroke-width="1.8"/></g>';
    }
    String ana = '#4B5563', kenar = '#2B313C', kol = '#46505E', detay = '#B4BFCF', omuz = '', simge = '';
    switch (id) {
      case 'ust_kasif':
        ana = '#22A559'; kenar = '#14532D'; kol = '#16A34A'; detay = '#FDE047';
        simge = '<circle cx="61" cy="96" r="5" fill="#FDE047" stroke="#854D0E" stroke-width="1.6"/>';
        break;
      case 'ust_kaptan':
        ana = '#1E3A8A'; kenar = '#0F172A'; kol = '#1D4ED8'; detay = '#FACC15';
        omuz = '<ellipse cx="35" cy="84" rx="7" ry="4" fill="#FACC15" stroke="#92400E" stroke-width="1.6"/><ellipse cx="87" cy="84" rx="7" ry="4" fill="#FACC15" stroke="#92400E" stroke-width="1.6"/>';
        simge = '<circle cx="53" cy="92" r="2.2" fill="#FACC15"/><circle cx="69" cy="92" r="2.2" fill="#FACC15"/><circle cx="53" cy="102" r="2.2" fill="#FACC15"/><circle cx="69" cy="102" r="2.2" fill="#FACC15"/>';
        break;
      case 'ust_uzay':
        ana = '#F8FAFC'; kenar = '#475569'; kol = '#E2E8F0'; detay = '#38BDF8';
        simge = '<rect x="52" y="90" width="18" height="12" rx="3" fill="#38BDF8" stroke="#0369A1" stroke-width="1.8"/><circle cx="57" cy="96" r="2" fill="#EF4444"/><circle cx="65" cy="96" r="2" fill="#22C55E"/>';
        break;
      case 'ust_gokbilimci':
        ana = '#3730A3'; kenar = '#1E1B4B'; kol = '#4338CA'; detay = '#FDE047';
        simge = '<polygon points="61,88 63,93 68,94 64,97 65,102 61,99 57,102 58,97 54,94 59,93" fill="#FDE047"/><circle cx="46" cy="100" r="2" fill="#C4B5FD"/><circle cx="76" cy="100" r="2" fill="#C4B5FD"/>';
        break;
      case 'ust_muhafiz':
        // Temizlenmiş v56 Gümüş Muhafız: Altın 5 köşeli yıldız armalı kalkan
        ana = '#CBD5E1'; kenar = '#334155'; kol = '#94A3B8'; detay = '#38BDF8';
        omuz = '<path d="M27 86C27 77 39 76 42 84L37 91Z" fill="#E2E8F0" stroke="#334155" stroke-width="2"/><path d="M95 86C95 77 83 76 80 84L85 91Z" fill="#E2E8F0" stroke="#334155" stroke-width="2"/>';
        simge = '<path d="M53 88H69V99L61 106L53 99Z" fill="#2563EB" stroke="#1E3A8A" stroke-width="1.8"/><polygon points="61,90.5 62.6,94.2 66.6,94.6 63.6,97.2 64.5,101.2 61,99.1 57.5,101.2 58.4,97.2 55.4,94.6 59.4,94.2" fill="#FDE047"/>';
        break;
      case 'ust_savasci':
        ana = '#991B1B'; kenar = '#450A0A'; kol = '#B91C1C'; detay = '#FACC15';
        omuz = '<path d="M24 85C24 75 39 73 43 83L37 92Z" fill="#F59E0B" stroke="#78350F" stroke-width="2.2"/><path d="M98 85C98 75 83 73 79 83L85 92Z" fill="#F59E0B" stroke="#78350F" stroke-width="2.2"/>';
        simge = '<path d="M48 86H74L70 105H52Z" fill="#F59E0B" stroke="#78350F" stroke-width="1.8"/><circle cx="61" cy="95" r="4.5" fill="#FEF08A" stroke="#92400E" stroke-width="1.4"/>';
        break;
      case 'ust_kahraman':
        ana = '#2563EB'; kenar = '#1E3A8A'; kol = '#1D4ED8'; detay = '#FACC15';
        simge = '<polygon points="61,88 63.5,93.5 69.5,94.2 65,98.2 66.2,104 61,101 55.8,104 57,98.2 52.5,94.2 58.5,93.5" fill="#FFD43B" stroke="#B45309" stroke-width="1.5"/>';
        break;
      case 'ust_ejder':
        ana = '#6D28D9'; kenar = '#3B0764'; kol = '#7C3AED'; detay = '#FACC15';
        omuz = '<path d="M24 84L38 76L42 86L32 92Z" fill="#FACC15" stroke="#78350F" stroke-width="2"/><path d="M98 84L84 76L80 86L90 92Z" fill="#FACC15" stroke="#78350F" stroke-width="2"/>';
        simge = '<path d="M51 90L61 104L71 90Z" fill="#FACC15" stroke="#B45309" stroke-width="1.6"/><circle cx="61" cy="95" r="3" fill="#EC4899"/>';
        break;
    }
    return '<g><path d="M29 83C24 76 27 65 36 65H84C91 65 94 75 89 83Z" fill="$ana" stroke="$kenar" stroke-width="2.6" stroke-linejoin="round"/><path d="M33 85C35 77 45 74 61 74C77 74 86 78 89 87L91 108C91 112 86 114 80 114H41C35 114 31 111 31 107L33 85Z" fill="$ana" stroke="$kenar" stroke-width="2.8" stroke-linejoin="round"/><path d="M35 85C25 90 22 103 27 110C31 114 39 112 42 106L44 92" fill="$kol" stroke="$kenar" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/><path d="M87 85C97 90 100 103 95 110C91 114 83 112 80 106L78 92" fill="$kol" stroke="$kenar" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>$omuz<path d="M52 77L61 84L70 77Z" fill="#FFFFFF" stroke="$kenar" stroke-width="1.8"/><line x1="61" y1="84" x2="61" y2="113" stroke="$detay" stroke-width="2.4" stroke-dasharray="3 2"/>$simge</g>';
  }

  String _kollukSvg(String id) {
    if (id == 'kolluk_klasik') {
      return '<g><circle cx="29" cy="111" r="6.5" fill="#FFF0DC" stroke="#5C3419" stroke-width="2.3"/><circle cx="93" cy="111" r="6.5" fill="#FFF0DC" stroke="#5C3419" stroke-width="2.3"/></g>';
    }
    const styles = <String, List<String>>{
      'kolluk_kasif': ['#84CC16', '#3F6212', '#FACC15'],
      'kolluk_millitakim': ['#FFF0DC', '#991B1B', '#DC2626'],
      'kolluk_kaptan': ['#FFF0DC', '#78350F', '#FACC15'],
      'kolluk_uzay': ['#38BDF8', '#0369A1', '#FFFFFF'],
      'kolluk_gokbilimci': ['#6366F1', '#1E1B4B', '#FDE047'],
      'kolluk_muhafiz': ['#CBD5E1', '#334155', '#38BDF8'],
      'kolluk_savasci': ['#F59E0B', '#78350F', '#DC2626'],
      'kolluk_kahraman': ['#EF4444', '#991B1B', '#FACC15'],
      'kolluk_ejder': ['#F59E0B', '#92400E', '#A855F7'],
    };
    final s = styles[id] ?? ['#FFF0DC', '#5C3419', '#94A3B8'];
    return '<g><rect x="23" y="102" width="14" height="6" rx="3" fill="${s[2]}" stroke="${s[1]}" stroke-width="1.8"/><circle cx="29" cy="111" r="6.5" fill="${s[0]}" stroke="${s[1]}" stroke-width="2.2"/><rect x="85" y="102" width="14" height="6" rx="3" fill="${s[2]}" stroke="${s[1]}" stroke-width="1.8"/><circle cx="93" cy="111" r="6.5" fill="${s[0]}" stroke="${s[1]}" stroke-width="2.2"/></g>';
  }

  String _aksesuarSvg(String id) {
    switch (id) {
      case 'aksesuar_buyutec':
        return '<g><line x1="94" y1="110" x2="105" y2="82" stroke="#B45309" stroke-width="4.5" stroke-linecap="round"/><circle cx="108" cy="70" r="11" fill="#BAE6FD" fill-opacity="0.75" stroke="#F59E0B" stroke-width="3.6"/><path d="M103 65C105 63 108 63 111 65" stroke="#FFFFFF" stroke-width="2.2" stroke-linecap="round"/></g>';
      case 'aksesuar_millitakim':
        return '<g><circle cx="105" cy="108" r="11.5" fill="#FFFFFF" stroke="#1E293B" stroke-width="2.2"/><polygon points="105,101 109.5,104.5 108,110 102,110 100.5,104.5" fill="#DC2626"/><circle cx="105" cy="97" r="2.2" fill="#1E293B"/><circle cx="115" cy="106" r="2.2" fill="#1E293B"/><circle cx="95" cy="106" r="2.2" fill="#1E293B"/></g>';
      case 'aksesuar_kaptan':
        return '<g><rect x="95" y="74" width="12" height="34" rx="4" transform="rotate(18 101 91)" fill="#D97706" stroke="#78350F" stroke-width="2.2"/><rect x="99" y="64" width="10" height="16" rx="3" transform="rotate(18 104 72)" fill="#FACC15" stroke="#78350F" stroke-width="2"/><ellipse cx="108" cy="64" rx="6" ry="3.2" transform="rotate(18 108 64)" fill="#BAE6FD" stroke="#78350F" stroke-width="1.6"/></g>';
      case 'aksesuar_fener':
        return '<g><polygon points="106,66 95,46 118,46" fill="#FEF08A" opacity="0.65"/><rect x="97" y="80" width="10" height="28" rx="4" transform="rotate(14 102 94)" fill="#0284C7" stroke="#0C4A6E" stroke-width="2.2"/><ellipse cx="106" cy="75" rx="7.5" ry="4.5" transform="rotate(14 106 75)" fill="#FACC15" stroke="#B45309" stroke-width="2"/></g>';
      case 'aksesuar_gokbilimci':
        return '<g><line x1="94" y1="114" x2="107" y2="66" stroke="#4338CA" stroke-width="4.2" stroke-linecap="round"/><circle cx="108" cy="62" r="9.5" fill="#C4B5FD" stroke="#4338CA" stroke-width="2.2"/><path d="M108 55A6.5 6.5 0 1 0 113 66A4.8 4.8 0 1 1 108 55Z" fill="#FEF08A"/></g>';
      case 'aksesuar_muhafiz':
        return '<g><path d="M93 84H117V104C117 113 105 121 105 121C105 121 93 113 93 104Z" fill="#2563EB" stroke="#CBD5E1" stroke-width="3.2" stroke-linejoin="round"/><polygon points="105,91 107.2,96.2 112.5,97 108.5,100.8 109.5,106 105,103.2 100.5,106 101.5,100.8 97.5,97 102.8,96.2" fill="#FDE047"/></g>';
      case 'aksesuar_savasci':
        return '<g><line x1="95" y1="118" x2="106" y2="54" stroke="#B45309" stroke-width="4.2" stroke-linecap="round"/><path d="M106 56H122L116 68L122 80H102Z" fill="#DC2626" stroke="#FACC15" stroke-width="2.2" stroke-linejoin="round"/><polygon points="110,60 115,67 111,67 114,75 106,67 110,67" fill="#FEF08A"/></g>';
      case 'aksesuar_ruzgargulu':
        return '<g><line x1="94" y1="112" x2="106" y2="70" stroke="#475569" stroke-width="3.6" stroke-linecap="round"/><path d="M106 70L96 58L108 58Z" fill="#EF4444"/><path d="M106 70L118 60L118 72Z" fill="#3B82F6"/><path d="M106 70L116 82L104 82Z" fill="#22C55E"/><path d="M106 70L94 80L94 68Z" fill="#FACC15"/><circle cx="106" cy="70" r="3.2" fill="#FFFFFF" stroke="#1E293B" stroke-width="1.5"/></g>';
      case 'aksesuar_asa':
        return '<g><line x1="94" y1="112" x2="107" y2="66" stroke="#7C3AED" stroke-width="4.4" stroke-linecap="round"/><polygon points="107,50 110.8,59 120,60 113,66.5 114.8,76 107,71 99.2,76 101,66.5 94,60 103.2,59" fill="#FFD43B" stroke="#B45309" stroke-width="1.8" stroke-linejoin="round"/><circle cx="107" cy="64" r="3" fill="#EC4899"/></g>';
      default:
        return '';
    }
  }

  String _baslikSvg(String id) {
    switch (id) {
      case 'baslik_kasif':
        return '<g><ellipse cx="61" cy="27" rx="35" ry="7" fill="#D4A373" stroke="#7F4F24" stroke-width="2.4"/><path d="M38 25C40 10 82 10 84 25Z" fill="#E6BE8A" stroke="#7F4F24" stroke-width="2.4"/><rect x="38" y="21" width="46" height="5" fill="#22A559"/></g>';
      case 'baslik_millitakim':
        return '<g><path d="M33 34Q61 25 89 34L86 43Q61 35 36 43Z" fill="#DC2626" stroke="#881337" stroke-width="2.2" stroke-linejoin="round"/><circle cx="58" cy="35" r="3.4" fill="#FFFFFF"/><circle cx="59.4" cy="35" r="2.6" fill="#DC2626"/><polygon points="65.2,32.7 65.9,34.2 67.5,34.4 66.3,35.4 66.6,37 65.2,36.1 63.8,37 64.1,35.4 62.9,34.4 64.5,34.2" fill="#FFFFFF"/></g>';
      case 'baslik_kaptan':
        return '<g><path d="M24 30Q61 20 98 30Q88 11 61 9Q34 11 24 30Z" fill="#1E293B" stroke="#0F172A" stroke-width="2.5" stroke-linejoin="round"/><path d="M31 28Q61 22 91 28" stroke="#FACC15" stroke-width="3" fill="none" stroke-linecap="round"/><polygon points="61,13 63,18 68,18.5 64,21.5 65,26 61,23.5 57,26 58,21.5 54,18.5 59,18" fill="#FACC15"/></g>';
      case 'baslik_astronot':
        return '<g><circle cx="61" cy="53" r="36" fill="#A5E8FF" fill-opacity="0.22" stroke="#38BDF8" stroke-width="3.2"/><path d="M35 37C41 25 53 20 65 20" stroke="#FFFFFF" stroke-width="3.8" stroke-linecap="round" opacity="0.72"/><line x1="89" y1="30" x2="98" y2="14" stroke="#38BDF8" stroke-width="3" stroke-linecap="round"/><circle cx="99" cy="12" r="4.5" fill="#FFD43B" stroke="#B87600" stroke-width="2"/></g>';
      case 'baslik_gokbilimci':
        // Temizlenmiş v56 Gökbilimci: Gece mavisi ay-yıldızlı başlık
        return '<g><path d="M32 30C33 11 46 6 61 6C76 6 89 11 90 30Z" fill="#312E81" stroke="#1E1B4B" stroke-width="2.4" stroke-linejoin="round"/><rect x="31" y="25" width="60" height="6.5" rx="3.2" fill="#FACC15" stroke="#92400E" stroke-width="1.8"/><path d="M58 11A6 6 0 1 0 62 21.5A4.6 4.6 0 1 1 58 11Z" fill="#FEF08A"/><polygon points="68,12.5 69.2,15.2 72,15.5 69.8,17.3 70.5,20 68,18.5 65.5,20 66.2,17.3 64,15.5 66.8,15.2" fill="#FEF08A"/></g>';
      case 'baslik_muhafiz':
        return '<g><path d="M55 15C56 4 72 3 76 14C70 11 62 12 55 15Z" fill="#2563EB" stroke="#1E3A8A" stroke-width="2" stroke-linejoin="round"/><path d="M31 44C30 22 44 12 61 12C78 12 92 22 91 44L84 37Q61 28 38 37Z" fill="#CBD5E1" stroke="#334155" stroke-width="2.6" stroke-linejoin="round"/><line x1="61" y1="13" x2="61" y2="33" stroke="#64748B" stroke-width="2.4"/><circle cx="61" cy="27" r="3" fill="#38BDF8"/></g>';
      case 'baslik_savasci':
        return '<g><path d="M33 34L22 14L41 24Z" fill="#FEF08A" stroke="#92400E" stroke-width="2.2" stroke-linejoin="round"/><path d="M89 34L100 14L81 24Z" fill="#FEF08A" stroke="#92400E" stroke-width="2.2" stroke-linejoin="round"/><path d="M32 42C32 21 45 12 61 12C77 12 90 21 90 42L83 35Q61 27 39 35Z" fill="#F59E0B" stroke="#78350F" stroke-width="2.6" stroke-linejoin="round"/><circle cx="61" cy="24" r="4.5" fill="#DC2626" stroke="#FEF08A" stroke-width="1.6"/></g>';
      case 'baslik_kahraman':
        return '<g><path d="M34 32Q61 24 88 32L84 42Q61 36 38 42Z" fill="#E63946" stroke="#8C1722" stroke-width="2.2" stroke-linejoin="round"/><polygon points="61,20 64,29 73,30 66,35 68,43 61,39 54,43 56,35 49,30 58,29" fill="#FFD43B" stroke="#B45309" stroke-width="1.6"/></g>';
      case 'baslik_ejder':
        return '<g><path d="M38 25L44 7L54 17L61 3L68 17L78 7L84 25Z" fill="#FFD43B" stroke="#9C6500" stroke-width="2.5" stroke-linejoin="round"/><circle cx="61" cy="17" r="3.4" fill="#A855F7"/><circle cx="48" cy="19" r="2.4" fill="#38BDF8"/><circle cx="74" cy="19" r="2.4" fill="#22C55E"/></g>';
      default:
        return '';
    }
  }

  String _yuzBaslikSvg(String id) {
    switch (id) {
      case 'baslik_kasif':
        return '<ellipse cx="32" cy="15" rx="20" ry="4" fill="#D4A373" stroke="#7F4F24" stroke-width="1.6"/><path d="M19 14C21 6 43 6 45 14Z" fill="#E6BE8A" stroke="#7F4F24" stroke-width="1.6"/>';
      case 'baslik_millitakim':
        return '<path d="M15 18Q32 13 49 18L47 23Q32 19 17 23Z" fill="#DC2626"/><circle cx="32" cy="18" r="2.5" fill="#FFFFFF"/>';
      case 'baslik_kaptan':
        return '<path d="M12 16Q32 10 52 16Q46 6 32 5Q18 6 12 16Z" fill="#1E293B"/><circle cx="32" cy="11" r="2.2" fill="#FACC15"/>';
      case 'baslik_astronot':
        return '<circle cx="32" cy="32" r="28" fill="#A5E8FF" fill-opacity="0.2" stroke="#38BDF8" stroke-width="2.4"/>';
      case 'baslik_gokbilimci':
        return '<path d="M16 17C17 7 24 4 32 4C40 4 47 7 48 17Z" fill="#312E81"/><rect x="15" y="14" width="34" height="3.6" rx="1.8" fill="#FACC15"/><circle cx="32" cy="10" r="2.2" fill="#FEF08A"/>';
      case 'baslik_muhafiz':
        return '<path d="M16 22C16 11 23 6 32 6C41 6 48 11 48 22L44 18Q32 14 20 18Z" fill="#CBD5E1" stroke="#334155" stroke-width="1.6"/>';
      case 'baslik_savasci':
        return '<path d="M16 22C16 11 23 6 32 6C41 6 48 11 48 22L44 18Q32 14 20 18Z" fill="#F59E0B" stroke="#78350F" stroke-width="1.6"/><circle cx="32" cy="13" r="2.6" fill="#DC2626"/>';
      case 'baslik_kahraman':
        return '<path d="M16 17Q32 13 48 17L45 22Q32 19 19 22Z" fill="#E63946"/><circle cx="32" cy="16" r="3" fill="#FFD43B"/>';
      case 'baslik_ejder':
        return '<path d="M19 15L22 5L29 10L32 3L35 10L42 5L45 15Z" fill="#FFD43B" stroke="#9C6500" stroke-width="1.7" stroke-linejoin="round"/>';
      default:
        return '';
    }
  }

  String _buildFullSvg(HalpMood mood, Map<String, String> g) {
    final agiz = mood == HalpMood.sevinc
        ? '<path d="M55 71Q58.5 76 62 71.5Q65.5 76 69 71" stroke="#5C3419" stroke-width="2.7" stroke-linecap="round" stroke-linejoin="round" fill="none"/>'
        : (mood == HalpMood.merakli
            ? '<ellipse cx="62" cy="73.5" rx="3.2" ry="3.6" fill="#E87A7A" stroke="#5C3419" stroke-width="2.1"/>'
            : '<path d="M56 71.5Q59 75.2 62 72Q65 75.2 68 71.5" stroke="#5C3419" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" fill="none"/>');

    return '''<svg viewBox="0 0 128 144" fill="none" xmlns="http://www.w3.org/2000/svg">
      <ellipse cx="62" cy="136" rx="30" ry="6" fill="#2B3044" fill-opacity="0.14"/>
      ${_ustArkaSvg(g['ust'] ?? 'ust_klasik')}
      ${_pantolonSvg(g['pantolon'] ?? 'pantolon_klasik')}
      ${_ayakkabiSvg(g['ayakkabi'] ?? 'ayakkabi_klasik')}
      ${_ustGovdeSvg(g['ust'] ?? 'ust_klasik')}
      ${_kollukSvg(g['kolluk'] ?? 'kolluk_klasik')}
      ${_aksesuarSvg(g['aksesuar'] ?? 'aksesuar_klasik')}
      <circle cx="33" cy="60" r="6.4" fill="#FFF0DC" stroke="#5C3419" stroke-width="2.6"/>
      <path d="M31 58.5C32.5 58 34 59.5 33 61.5" stroke="#D99B78" stroke-width="1.8" stroke-linecap="round"/>
      <circle cx="91" cy="60" r="6.4" fill="#FFF0DC" stroke="#5C3419" stroke-width="2.6"/>
      <path d="M93 58.5C91.5 58 90 59.5 91 61.5" stroke="#D99B78" stroke-width="1.8" stroke-linecap="round"/>
      <ellipse cx="62" cy="57.5" rx="28.5" ry="26.5" fill="#FFF0DC" stroke="#5C3419" stroke-width="2.8"/>
      <path d="M33.5 55C30 43 32 29 44 22C53 17 68 16 79 19L84 16C84 21 86 24 89 31C92 39 92 47 90 54C87 46 84 40 78 39C74 44 68 45 63 41C58 46 51 46 47 42C42 46 37 47 35 45C34 48 34 52 33.5 55Z" fill="#FBC93D" stroke="#6B421A" stroke-width="2.7" stroke-linejoin="round"/>
      <ellipse cx="52" cy="27" rx="7" ry="3.2" transform="rotate(-14 52 27)" fill="#FEF08A" opacity="0.88"/>
      <ellipse cx="69" cy="24.5" rx="5.5" ry="2.6" transform="rotate(-8 69 24.5)" fill="#FEF08A" opacity="0.82"/>
      <path d="M47.5 48.5Q52 46.5 56.5 48.5" stroke="#854D1E" stroke-width="2.4" stroke-linecap="round"/>
      <path d="M67.5 48.5Q72 46.5 76.5 48.5" stroke="#854D1E" stroke-width="2.4" stroke-linecap="round"/>
      <circle cx="51.5" cy="58.5" r="6.4" fill="#3B2214"/>
      <ellipse cx="52" cy="61.5" rx="3.8" ry="2.2" fill="#6E3F22"/>
      <circle cx="49.5" cy="56.2" r="2.3" fill="#FFFFFF"/>
      <circle cx="54.2" cy="61" r="1.1" fill="#FFFFFF"/>
      <circle cx="72.5" cy="58.5" r="6.4" fill="#3B2214"/>
      <ellipse cx="73" cy="61.5" rx="3.8" ry="2.2" fill="#6E3F22"/>
      <circle cx="70.5" cy="56.2" r="2.3" fill="#FFFFFF"/>
      <circle cx="75.2" cy="61" r="1.1" fill="#FFFFFF"/>
      <ellipse cx="42.5" cy="66.5" rx="5" ry="2.8" fill="#F9A89B" opacity="0.72"/>
      <ellipse cx="81.5" cy="66.5" rx="5" ry="2.8" fill="#F9A89B" opacity="0.72"/>
      <circle cx="62" cy="65" r="1.8" fill="#E08E80"/>
      $agiz
      ${_baslikSvg(g['baslik'] ?? 'baslik_klasik')}
    </svg>''';
  }

  String _buildFaceSvg(HalpMood mood, Map<String, String> g) {
    final agiz = mood == HalpMood.sevinc
        ? '<path d="M26 44Q29 48.2 32 44.6Q35 48.2 38 44" stroke="#5C3419" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" fill="none"/>'
        : (mood == HalpMood.merakli
            ? '<circle cx="32" cy="46" r="2.5" fill="#E87A7A" stroke="#5C3419" stroke-width="1.6"/>'
            : '<path d="M27 44.5Q29.5 47.6 32 45Q34.5 47.6 37 44.5" stroke="#5C3419" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round" fill="none"/>');

    return '''<svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
      <circle cx="32" cy="34.5" r="23.5" fill="#FFF0DC" stroke="#5C3419" stroke-width="2.5"/>
      <path d="M9 32C7 22 9 11 19 7C27 4 38 4 46 7L50 5C50 9 52 12 54 17C56 23 56 28 54.5 33C52 26 49 22 44 21C41 25 36 26 32 23C28 27 23 27 20 24C16 27 12 27 10.5 26C10 28 9.5 30 9 32Z" fill="#FBC93D" stroke="#6B421A" stroke-width="2.2" stroke-linejoin="round"/>
      <ellipse cx="24" cy="12" rx="5.5" ry="2.4" transform="rotate(-12 24 12)" fill="#FEF08A" opacity="0.85"/>
      <ellipse cx="38" cy="10.5" rx="4.2" ry="2" fill="#FEF08A" opacity="0.8"/>
      <circle cx="23.5" cy="34" r="5" fill="#3B2214"/>
      <ellipse cx="24" cy="36.2" rx="3" ry="1.7" fill="#6E3F22"/>
      <circle cx="22" cy="32.2" r="1.8" fill="#FFFFFF"/>
      <circle cx="25.6" cy="35.8" r="0.9" fill="#FFFFFF"/>
      <circle cx="40.5" cy="34" r="5" fill="#3B2214"/>
      <ellipse cx="41" cy="36.2" rx="3" ry="1.7" fill="#6E3F22"/>
      <circle cx="39" cy="32.2" r="1.8" fill="#FFFFFF"/>
      <circle cx="42.6" cy="35.8" r="0.9" fill="#FFFFFF"/>
      <ellipse cx="16.5" cy="40.5" rx="4" ry="2.2" fill="#F9A89B" opacity="0.72"/>
      <ellipse cx="47.5" cy="40.5" rx="4" ry="2.2" fill="#F9A89B" opacity="0.72"/>
      <circle cx="32" cy="39.5" r="1.4" fill="#E08E80"/>
      $agiz
      ${_yuzBaslikSvg(g['baslik'] ?? 'baslik_klasik')}
    </svg>''';
  }
}
