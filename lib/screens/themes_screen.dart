import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/cat.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final cur = themeColors[st.themeIndex];
    return ListView(
      padding: const EdgeInsets.only(bottom: kNavSpace),
      children: [
        GraffitiHeader(title: s.tabThemes, sub: s.themesSub, p: p),
        const SizedBox(height: 16),
        // معاينة الثيم الحالي
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            height: 210,
            decoration: BoxDecoration(
              color: const Color(0xFF0B0F22),
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [BoxShadow(color: Color(0x4012162A), blurRadius: 40, offset: Offset(0, 20))],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _PreviewBg(p.accent))),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Center(child: AnimatedCat(width: 170, accent: p.accent, animate: st.animations)),
              ),
              PositionedDirectional(
                top: 18,
                start: 20,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.currentTheme, style: const TextStyle(fontSize: 12, color: Color(0xFFAEB8D4))),
                  Text('${s.appName} ${st.ar ? cur.nameAr : cur.nameEn}', style: graffiti(28, Colors.white)),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        // كروت الألوان
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            for (var i = 0; i < themeColors.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == st.themeIndex,
                  label: st.ar ? themeColors[i].nameAr : themeColors[i].nameEn,
                  child: GestureDetector(
                    onTap: () => st.setTheme(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 100,
                      decoration: BoxDecoration(
                        color: themeColors[i].color,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: i == st.themeIndex
                            ? [BoxShadow(color: p.bg, spreadRadius: 3), BoxShadow(color: themeColors[i].color, spreadRadius: 6)]
                            : const [BoxShadow(color: Color(0x1F12162A), blurRadius: 14, offset: Offset(0, 6))],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(alignment: Alignment.bottomCenter, children: [
                        Positioned(
                          top: 8,
                          left: 0,
                          right: 0,
                          child: ExcludeSemantics(
                            child: Text(st.ar ? themeColors[i].nameAr : themeColors[i].nameEn,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                          ),
                        ),
                        Transform.translate(offset: const Offset(0, 2), child: Svg(CatArt.tile(), width: 56, height: 48)),
                      ]),
                    ),
                  ),
                ),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: HCard(
            p: p,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(children: [
              SizedBox(
                height: 56,
                child: Row(children: [
                  Expanded(child: Text(s.darkMode, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.ink))),
                  HSwitch(value: st.dark, p: p, onChanged: st.setDark),
                ]),
              ),
              SizedBox(
                height: 56,
                child: Row(children: [
                  Expanded(child: Text(s.animations, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.ink))),
                  HSwitch(value: st.animations, p: p, onChanged: st.setAnimations),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 18),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Transform.rotate(angle: -0.05, child: Text(s.stayFresh, style: graffiti(30, p.ink))),
          const SizedBox(width: 10),
          Svg(CatArt.crown(p.accent), width: 30, height: 24),
        ]),
      ],
    );
  }
}

class _PreviewBg extends CustomPainter {
  final Color accent;
  _PreviewBg(this.accent);
  @override
  void paint(Canvas c, Size size) {
    final sx = size.width / 350, sy = size.height / 210;
    final b = Paint()..color = const Color(0xFF121A3A);
    for (final r in const [[10.0, 60.0, 40.0, 150.0], [56.0, 30.0, 34.0, 180.0], [260.0, 50.0, 38.0, 160.0], [304.0, 80.0, 40.0, 130.0]]) {
      c.drawRect(Rect.fromLTWH(r[0] * sx, r[1] * sy, r[2] * sx, r[3] * sy), b);
    }
    final wave = Path()
      ..moveTo(-10 * sx, 170 * sy)
      ..cubicTo(80 * sx, 120 * sy, 200 * sx, 200 * sy, 360 * sx, 120 * sy)
      ..lineTo(360 * sx, 210 * sy)
      ..lineTo(-10 * sx, 210 * sy)
      ..close();
    c.drawPath(wave, Paint()..color = accent.withValues(alpha: 0.85));
  }

  @override
  bool shouldRepaint(_PreviewBg o) => o.accent != accent;
}
