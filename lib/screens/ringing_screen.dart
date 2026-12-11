import 'dart:async';
import 'dart:math';

import 'package:alarm/alarm.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../l10n/strings.dart';
import '../models/alarm_item.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/cat.dart';

enum _Stage { ringing, math, shake, solved }

class RingingScreen extends StatefulWidget {
  final AlarmSettings settings;
  const RingingScreen({super.key, required this.settings});
  @override
  State<RingingScreen> createState() => _RingingScreenState();
}

class _RingingScreenState extends State<RingingScreen> {
  _Stage stage = _Stage.ringing;
  late String question;
  late int answerValue;
  String input = '';
  bool wrong = false;
  int shakes = 0;
  static const shakesNeeded = 20;
  StreamSubscription<UserAccelerometerEvent>? _acc;
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);
  bool _stopped = false;

  @override
  void initState() {
    super.initState();
    _newQuestion(AppScope.read(context).difficulty);
  }

  void _newQuestion(int level) {
    final r = Random();
    switch (level) {
      case 0:
        final x = 10 + r.nextInt(40), y = 10 + r.nextInt(40);
        question = '$x + $y';
        answerValue = x + y;
      case 2:
        final x = 6 + r.nextInt(7), y = 3 + r.nextInt(7), z = 10 + r.nextInt(30);
        question = '$x × $y + $z';
        answerValue = x * y + z;
      default:
        final x = 3 + r.nextInt(7), y = 3 + r.nextInt(7);
        question = '$x × $y';
        answerValue = x * y;
    }
  }

  @override
  void dispose() {
    _acc?.cancel();
    super.dispose();
  }

  Future<void> _stop() async {
    if (_stopped) return;
    _stopped = true;
    await AppScope.read(context).afterRing(widget.settings.id);
  }

  void _dismiss(AlarmItem? a) {
    switch (a?.challenge ?? Challenge.math) {
      case Challenge.none:
        _stop();
        setState(() => stage = _Stage.solved);
      case Challenge.math:
        setState(() => stage = _Stage.math);
      case Challenge.shake:
        setState(() => stage = _Stage.shake);
        _acc = userAccelerometerEventStream().listen((e) {
          final g = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
          final now = DateTime.now();
          if (g > 14 && now.difference(_last).inMilliseconds > 250) {
            _last = now;
            setState(() => shakes++);
            if (shakes >= shakesNeeded) {
              _acc?.cancel();
              _stop();
              setState(() => stage = _Stage.solved);
            }
          }
        });
    }
  }

  void _press(String k) {
    setState(() {
      wrong = false;
      if (k == 'del') {
        if (input.isNotEmpty) input = input.substring(0, input.length - 1);
      } else if (k == 'ok') {
        if (int.tryParse(input) == answerValue) {
          _stop();
          stage = _Stage.solved;
        } else {
          wrong = true;
          input = '';
        }
      } else if (input.length < 3) {
        input += k;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final a = st.byId(widget.settings.id);
    return Directionality(
      textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
      child: PopScope(
        canPop: stage == _Stage.solved,
        child: Scaffold(
          backgroundColor: Palette.ringBg,
          body: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: switch (stage) {
                _Stage.ringing => _ringing(st, p, s, a),
                _Stage.math => _math(p, s),
                _Stage.shake => _shake(p, s),
                _Stage.solved => _solved(p, s),
              },
            ),
          ),
        ),
      ),
    );
  }

  // الساعة فوك، البزونة بالنص، وزر الإطفاء جوّا
  Widget _ringing(AppState st, Palette p, S s, AlarmItem? a) {
    final at = widget.settings.dateTime;
    final (time, ampm) = st.fmt(at.hour, at.minute);
    final label = a?.label ?? widget.settings.notificationSettings.title;
    final ch = a?.challenge ?? Challenge.math;
    return LayoutBuilder(
      key: const ValueKey('ring'),
      builder: (context, box) {
        final w = box.maxWidth - 40;
        final sceneH = min(w * 370 / 350, box.maxHeight * 0.46);
        return Stack(children: [
          PositionedDirectional(top: 18, end: 24, child: Svg(CatArt.crown(Palette.ringSub), width: 26, height: 22)),
          Column(children: [
            const SizedBox(height: 18),
            Text(st.dateLabel(DateTime.now()), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Palette.ringSub)),
            FittedBox(
              child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Directionality(textDirection: TextDirection.ltr, child: Text(time, style: clockText(104, Palette.ringInk))),
                if (ampm.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(ampm, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: p.accent)),
                ],
              ]),
            ),
            Text('$label · ${s.getUp}', style: const TextStyle(fontSize: 15, color: Color(0xFFC9D1E6))),
            const SizedBox(height: 18),
            // المشهد: شباك ومدينة وحافة والبزونة عليها
            Container(
              width: w,
              height: sceneH,
              decoration: BoxDecoration(
                color: const Color(0xFF0E1430),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: const Color(0x0FFFFFFF)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(children: [
                Positioned.fill(child: CustomPaint(painter: _Scene(p.accent))),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: sceneH * 0.15,
                  child: Center(child: AnimatedCat(width: min(260, w * 0.74), accent: p.accent, mood: CatMood.ring, animate: st.animations)),
                ),
                if (st.animations) Positioned(right: w * 0.1, top: sceneH * 0.22, child: const _Zzz()),
              ]),
            ),
            const Spacer(),
            Semantics(
              button: true,
              label: s.dismiss,
              child: GestureDetector(
                onTap: () => _dismiss(a),
                child: Container(
                  width: 300,
                  height: 68,
                  decoration: BoxDecoration(
                    color: p.accent,
                    borderRadius: BorderRadius.circular(34),
                    boxShadow: const [
                      BoxShadow(color: Color(0x0FFFFFFF), spreadRadius: 8),
                      BoxShadow(color: Color(0x80000000), blurRadius: 40, offset: Offset(0, 18)),
                    ],
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(CupertinoIcons.power, color: Colors.white, size: 26),
                    const SizedBox(width: 12),
                    ExcludeSemantics(child: Text(s.dismiss, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white))),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () async {
                await st.snooze(widget.settings.id);
                if (mounted) Navigator.of(this.context).pop();
              },
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFC9D1E6), minimumSize: const Size(0, 44)),
              icon: const Icon(CupertinoIcons.moon, size: 18),
              label: Text(s.snoozeFor(a?.snoozeMinutes ?? st.snoozeMinutes), style: const TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w500)),
            ),
            if (ch != Challenge.none)
              Text(ch == Challenge.math ? s.needMath : s.needShake, style: const TextStyle(fontSize: 12, color: Color(0xFF8E9AB8))),
            const SizedBox(height: 16),
          ]),
        ]);
      },
    );
  }

  // صحصح دماغك: المسألة والكيبورد
  Widget _math(Palette p, S s) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'del', '0', 'ok'];
    final parts = question.split(' ');
    return ListView(
      key: const ValueKey('math'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.wakeBrain, style: graffiti(34, Palette.ringInk)),
              Text(s.solveIt, style: const TextStyle(fontSize: 14, color: Palette.ringSub)),
            ]),
          ),
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: Palette.ringKey, borderRadius: BorderRadius.circular(16)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFFF5A6A), shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(s.stillRinging, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFFC9D1E6))),
            ]),
          ),
        ]),
        const SizedBox(height: 56),
        Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 54, 20, 18),
            decoration: BoxDecoration(
              color: Palette.ringCard,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0x12FFFFFF)),
            ),
            child: Column(children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: FittedBox(
                  child: Row(children: [
                    for (final t in [...parts, '='])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        child: Text(t,
                            style: clockText(56, t == '=' ? const Color(0xFF5E6A8A) : (t == '×' || t == '+' ? p.accent : Palette.ringInk))),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: 180,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Palette.ringBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: wrong ? const Color(0xFFFF5A6A) : p.accent, width: 2),
                ),
                child: Text(input.isEmpty ? '؟' : input, style: clockText(44, input.isEmpty ? const Color(0xFF5E6A8A) : Palette.ringInk)),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 20,
                child: Text(wrong ? s.wrong : '', style: const TextStyle(fontSize: 13, color: Color(0xFFFF5A6A))),
              ),
            ]),
          ),
          Positioned(top: -48, child: Svg(CatArt.wink(p.accent), width: 120, height: 66)),
        ]),
        const SizedBox(height: 22),
        Directionality(
          textDirection: TextDirection.ltr,
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.62,
            children: [
              for (final k in keys)
                TextButton(
                  onPressed: () => _press(k),
                  style: TextButton.styleFrom(
                    backgroundColor: k == 'ok' ? p.accent : (k == 'del' ? Palette.ringKeyAlt : Palette.ringKey),
                    foregroundColor: Palette.ringInk,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    textStyle: TextStyle(fontFamily: kUi, fontSize: k.length == 1 ? 28 : 17, fontWeight: FontWeight.w700),
                  ),
                  child: Text(k == 'del' ? s.clear : (k == 'ok' ? s.confirm : k)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _shake(Palette p, S s) => Center(
        key: const ValueKey('shake'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Svg(CatArt.wink(p.accent), width: 160, height: 88),
            const SizedBox(height: 12),
            Text(s.shakeTitle, style: graffiti(40, Palette.ringInk)),
            Text(s.shakeBody, style: const TextStyle(fontSize: 15, color: Palette.ringSub)),
            const SizedBox(height: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(value: shakes / shakesNeeded, minHeight: 14, backgroundColor: Palette.ringKey, color: p.accent),
            ),
            const SizedBox(height: 10),
            Directionality(textDirection: TextDirection.ltr, child: Text('$shakes / $shakesNeeded', style: clockText(28, Palette.ringInk))),
          ]),
        ),
      );

  Widget _solved(Palette p, S s) => Center(
        key: const ValueKey('solved'),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
              child: const Icon(CupertinoIcons.checkmark_alt, color: Colors.white, size: 52),
            ),
            const SizedBox(height: 18),
            Text(s.rightTitle, textAlign: TextAlign.center, style: graffiti(40, Palette.ringInk)),
            const SizedBox(height: 6),
            Text(s.rightBody, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.7, color: Palette.ringSub)),
            const SizedBox(height: 22),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                backgroundColor: Palette.ringKey,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 28),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(fontFamily: kUi, fontSize: 16, fontWeight: FontWeight.w700),
              ),
              child: Text(s.backToAlarms),
            ),
          ]),
        ),
      );
}

/// شباك بالليل: مدينة، قمر، وحافة كونكريت
class _Scene extends CustomPainter {
  final Color accent;
  _Scene(this.accent);
  @override
  void paint(Canvas c, Size size) {
    final sx = size.width / 350, sy = size.height / 370;
    Rect r(double x, double y, double w, double h) => Rect.fromLTWH(x * sx, y * sy, w * sx, h * sy);
    c.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF111A3D));
    c.drawCircle(Offset(270 * sx, 70 * sy), 26 * sx, Paint()..color = const Color(0xE6E8ECF8));
    c.drawCircle(Offset(280 * sx, 64 * sy), 24 * sx, Paint()..color = const Color(0xFF111A3D));
    final bld = Paint()..color = const Color(0xFF0A1030);
    for (final b in const [
      [10.0, 130.0, 46.0, 170.0], [62.0, 96.0, 38.0, 204.0], [108.0, 150.0, 52.0, 150.0],
      [190.0, 110.0, 44.0, 190.0], [240.0, 140.0, 40.0, 160.0], [288.0, 90.0, 50.0, 210.0],
    ]) {
      c.drawRect(r(b[0], b[1], b[2], b[3]), bld);
    }
    final win = Paint()..color = accent;
    for (final w in const [[70.0, 110.0], [84.0, 130.0], [20.0, 150.0], [200.0, 130.0], [214.0, 160.0], [300.0, 110.0], [318.0, 140.0], [120.0, 170.0]]) {
      c.drawRect(r(w[0], w[1], 6, 8), win);
    }
    final frame = Paint()..color = const Color(0xFF1A2244);
    c.drawRect(r(0, 0, 350, 12), frame);
    c.drawRect(r(169, 0, 12, 270), frame);
    c.drawRect(r(0, 0, 12, 270), frame);
    c.drawRect(r(338, 0, 12, 270), frame);
    c.drawRect(r(0, 262, 350, 108), Paint()..color = const Color(0xFF232B4C));
    c.drawRect(r(0, 262, 350, 14), Paint()..color = const Color(0xFF2E375C));
    final crack = Paint()
      ..color = const Color(0xFF1A213E)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(30 * sx, 300 * sy), Offset(50 * sx, 306 * sy), crack);
    c.drawLine(Offset(240 * sx, 320 * sy), Offset(270 * sx, 316 * sy), crack);
    final paint = Paint()
      ..color = accent.withValues(alpha: 0.55)
      ..strokeWidth = 10 * sx
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c.drawPath(Path()..moveTo(260 * sx, 300 * sy)..cubicTo(290 * sx, 290 * sy, 320 * sx, 310 * sy, 350 * sx, 296 * sy), paint);
  }

  @override
  bool shouldRepaint(_Scene o) => o.accent != accent;
}

/// Zzz طايرة
class _Zzz extends StatefulWidget {
  const _Zzz();
  @override
  State<_Zzz> createState() => _ZzzState();
}

class _ZzzState extends State<_Zzz> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => SizedBox(
            width: 70,
            height: 90,
            child: Stack(children: [
              for (var i = 0; i < 3; i++)
                Builder(builder: (context) {
                  final t = (_c.value + i / 3) % 1;
                  return Positioned(
                    left: 6 + t * 34,
                    bottom: t * 70,
                    child: Opacity(
                      opacity: sin(t * pi).clamp(0, 1),
                      child: Text(i == 2 ? 'Z' : 'z',
                          style: TextStyle(fontFamily: kUi, fontWeight: FontWeight.w700, fontSize: 18 + t * 16, color: const Color(0xFFC9D1E6))),
                    ),
                  );
                }),
            ]),
          ),
        ),
      );
}
