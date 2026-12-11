import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

/// رسومات بزونة حبزبز (نفس رسمة التصميم)
class CatArt {
  static const _body = '''
<path d="M26 168 C26 124 55 100 100 100 C145 100 174 124 174 168 Z" fill="#0A0D1A"/>
<path d="M44 74 L50 22 L88 52 Z" fill="#0A0D1A"/><path d="M156 74 L150 22 L112 52 Z" fill="#0A0D1A"/>''';

  /// البزونة الكاملة: سماعات وتاج وعيون مضوية (شاشة الرنين)
  static String full(Color accent, {bool awake = false}) {
    final a = hex(accent);
    final eyes = awake
        ? '''<ellipse cx="76" cy="92" rx="15" ry="14" fill="#fff"/><ellipse cx="124" cy="92" rx="15" ry="14" fill="#fff"/>
<circle cx="78" cy="95" r="6" fill="#0A0D1A"/><circle cx="122" cy="95" r="6" fill="#0A0D1A"/>'''
        : '''<path d="M60 90 L92 94 Q80 104 64 98 Z" fill="#fff"/><path d="M140 90 L108 94 Q120 104 136 98 Z" fill="#fff"/>''';
    final glow = awake
        ? '<ellipse cx="76" cy="92" rx="22" ry="20" fill="#fff" opacity=".12"/><ellipse cx="124" cy="92" rx="22" ry="20" fill="#fff" opacity=".12"/>'
        : '<ellipse cx="76" cy="95" rx="22" ry="10" fill="#fff" opacity=".14"/><ellipse cx="124" cy="95" rx="22" ry="10" fill="#fff" opacity=".14"/>';
    return '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 172">
<ellipse cx="100" cy="168" rx="86" ry="6" fill="#000" opacity=".35"/>
$_body
<path d="M54 60 L57 36 L76 52 Z" fill="#1B2240"/><path d="M146 60 L143 36 L124 52 Z" fill="#1B2240"/>
<ellipse cx="100" cy="88" rx="64" ry="50" fill="#0A0D1A"/>
<path d="M38 86 C38 22 162 22 162 86" fill="none" stroke="#262E4D" stroke-width="9" stroke-linecap="round"/>
<rect x="24" y="72" width="26" height="42" rx="12" fill="#1E2542"/><rect x="150" y="72" width="26" height="42" rx="12" fill="#1E2542"/>
<rect x="153" y="78" width="20" height="30" rx="9" fill="none" stroke="$a" stroke-width="2.5"/>
<path d="M156 98 L158 87 L162 92 L163 84 L164 92 L168 87 L170 98 Z" fill="$a"/>
<path d="M86 40 L89 26 L95 33 L100 22 L105 33 L111 26 L114 40 Z" fill="$a"/>
$glow
$eyes
<path d="M96 108 L104 108 L100 112 Z" fill="#2A3354"/>
<ellipse cx="66" cy="164" rx="22" ry="10" fill="#141A30"/><ellipse cx="134" cy="164" rx="22" ry="10" fill="#141A30"/>
</svg>''';
  }

  /// البزونة الصغيرة داخل كروت المنبهات والبروفايل
  static String tile({String crown = '#fff'}) => '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 170">
<path d="M30 170 C30 125 55 102 100 102 C145 102 170 125 170 170 Z" fill="#0A0D1A"/>
<path d="M44 74 L50 22 L88 52 Z" fill="#0A0D1A"/><path d="M156 74 L150 22 L112 52 Z" fill="#0A0D1A"/>
<ellipse cx="100" cy="88" rx="64" ry="50" fill="#0A0D1A"/>
<path d="M38 86 C38 22 162 22 162 86" fill="none" stroke="#2A3254" stroke-width="10"/>
<rect x="24" y="72" width="26" height="42" rx="12" fill="#232A48"/><rect x="150" y="72" width="26" height="42" rx="12" fill="#232A48"/>
<path d="M86 40 L89 26 L95 33 L100 22 L105 33 L111 26 L114 40 Z" fill="$crown"/>
<path d="M60 90 L92 94 Q80 104 64 98 Z" fill="#fff"/><path d="M140 90 L108 94 Q120 104 136 98 Z" fill="#fff"/>
</svg>''';

  /// بزونة نايمة باهتة (أسفل قائمة المنبهات)
  static String sleeping(Color c, Color line) => '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 170">
<path d="M20 170 C20 128 60 112 100 112 C140 112 180 128 180 170 Z" fill="${hex(c)}"/>
<ellipse cx="100" cy="118" rx="60" ry="40" fill="${hex(c)}"/>
<path d="M50 96 L56 54 L86 82 Z" fill="${hex(c)}"/><path d="M150 96 L144 54 L114 82 Z" fill="${hex(c)}"/>
<path d="M62 120 Q76 126 90 120" stroke="${hex(line)}" stroke-width="4" fill="none" stroke-linecap="round"/>
<path d="M110 120 Q124 126 138 120" stroke="${hex(line)}" stroke-width="4" fill="none" stroke-linecap="round"/>
</svg>''';

  /// راس البزونة تبحلق (فوك شاشة الإحصائيات)
  static String peek(Color accent) => '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 120">
<path d="M44 84 L50 32 L88 62 Z" fill="#0A0D1A"/><path d="M156 84 L150 32 L112 62 Z" fill="#0A0D1A"/>
<ellipse cx="100" cy="110" rx="66" ry="54" fill="#0A0D1A"/>
<path d="M86 50 L89 36 L95 43 L100 32 L105 43 L111 36 L114 50 Z" fill="${hex(accent)}"/>
<path d="M62 102 Q76 92 90 102 Q76 108 62 102 Z" fill="#fff"/><path d="M110 102 Q124 92 138 102 Q124 108 110 102 Z" fill="#fff"/>
</svg>''';

  /// راس فوك بطاقة المسألة، عين مفتوحة وعين نعسانة
  static String wink(Color accent) => '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 110">
<path d="M44 74 L50 22 L88 52 Z" fill="#0A0D1A"/><path d="M156 74 L150 22 L112 52 Z" fill="#0A0D1A"/>
<ellipse cx="100" cy="92" rx="64" ry="46" fill="#0A0D1A"/>
<path d="M38 90 C38 26 162 26 162 90" fill="none" stroke="#262E4D" stroke-width="9" stroke-linecap="round"/>
<path d="M86 44 L89 30 L95 37 L100 26 L105 37 L111 30 L114 44 Z" fill="${hex(accent)}"/>
<path d="M62 92 Q76 80 90 92 Q76 100 62 92 Z" fill="#fff"/>
<path d="M140 94 L108 98 Q120 104 136 102 Z" fill="#fff"/>
</svg>''';

  static const crownPath = 'M2 20 L4 4 L9 11 L13 2 L17 11 L22 4 L24 20 Z';
  static String crown(Color c, {bool filled = false}) => '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 26 22">
<path d="$crownPath" fill="${filled ? hex(c) : 'none'}" stroke="${hex(c)}" stroke-width="2" stroke-linejoin="round"/></svg>''';
}

class Svg extends StatelessWidget {
  final String src;
  final double? width, height;
  const Svg(this.src, {super.key, this.width, this.height});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: SvgPicture.string(src, width: width, height: height));
}

enum CatMood { sleep, ring }

/// البزونة المتحركة: تتنفس وهي نايمة، وترجف لما يرن المنبه
class AnimatedCat extends StatefulWidget {
  final double width;
  final Color accent;
  final CatMood mood;
  final bool animate;
  const AnimatedCat({super.key, required this.width, required this.accent, this.mood = CatMood.sleep, this.animate = true});
  @override
  State<AnimatedCat> createState() => _AnimatedCatState();
}

class _AnimatedCatState extends State<AnimatedCat> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void didUpdateWidget(AnimatedCat old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_c.isAnimating) _c.repeat();
    if (!widget.animate) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.width;
    final h = w * 172 / 200;
    final ring = widget.mood == CatMood.ring;
    final src = CatArt.full(widget.accent);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value * 2 * pi;
        double sy = 1, rot = 0, dy = 0;
        if (widget.animate) {
          if (ring) {
            rot = sin(t * 30) * 0.05;
            dy = -(sin(t * 6).abs()) * w * 0.05;
          } else {
            sy = 1 + sin(t) * 0.025;
          }
        }
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: rot,
            alignment: Alignment.bottomCenter,
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(1 + (1 - sy) * 0.5, sy, 1),
              child: child,
            ),
          ),
        );
      },
      child: Svg(src, width: w, height: h),
    );
  }
}
