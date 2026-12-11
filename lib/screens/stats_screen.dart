import 'dart:math';

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/cat.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int period = 1; // 0 أسبوع، 1 شهر، 2 سنة

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final now = DateTime.now();
    final from = now.subtract(Duration(days: [7, 30, 365][period]));
    final recs = st.history.where((r) => r.scheduled.isAfter(from)).toList();
    final total = recs.length;
    final ok = recs.where((r) => r.onTime).length;
    final pct = total == 0 ? 0 : (ok * 100 / total).round();
    String avg = '—';
    if (total > 0) {
      final m = recs.map((r) => r.dismissed.hour * 60 + r.dismissed.minute).reduce((a, b) => a + b) ~/ total;
      final (t, ap) = st.fmt(m ~/ 60, m % 60);
      avg = ap.isEmpty ? t : '$t $ap';
    }

    // أيام هذا الأسبوع من السبت
    final startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: st.dayIndex(now.weekday)));
    final bars = List.generate(7, (i) {
      final day = startOfWeek.add(Duration(days: i));
      final dayRecs = st.history.where((r) => r.dismissed.year == day.year && r.dismissed.month == day.month && r.dismissed.day == day.day).toList();
      if (dayRecs.isEmpty) return (0.08, p.toggleOff);
      final first = dayRecs.reduce((a, b) => a.dismissed.isBefore(b.dismissed) ? a : b);
      final mins = first.dismissed.hour * 60 + first.dismissed.minute;
      final h = (1 - ((mins - 180) / (720 - 180))).clamp(0.15, 1.0);
      return (h, first.onTime ? p.accent : p.sub);
    });

    return ListView(
      padding: const EdgeInsets.only(bottom: kNavSpace),
      children: [
        GraffitiHeader(title: s.tabStats, sub: s.statsSub, p: p, trailing: Svg(CatArt.peek(p.accent), width: 96, height: 58)),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: HSegmented<int>(p: p, items: {0: s.week, 1: s.month, 2: s.year}, value: period, onChanged: (v) => setState(() => period = v)),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: HCard(
            p: p,
            padding: const EdgeInsets.all(20),
            radius: 26,
            child: Row(children: [
              SizedBox(
                width: 130,
                height: 130,
                child: Stack(alignment: Alignment.center, children: [
                  CustomPaint(size: const Size(130, 130), painter: _Ring(pct / 100, p.accent, p.segTrack)),
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    Directionality(textDirection: TextDirection.ltr, child: Text('$pct%', style: clockText(34, p.ink))),
                    Text(s.onTime, style: TextStyle(fontSize: 12, color: p.sub)),
                  ]),
                ]),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Directionality(textDirection: TextDirection.ltr, child: Text('$ok / $total', style: clockText(24, p.ink))),
                  Text(s.alarmsMet, style: TextStyle(fontSize: 12, color: p.sub)),
                  Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Container(height: 1, color: p.segTrack)),
                  Text(avg, style: clockText(24, p.ink)),
                  Text(s.avgWake, style: TextStyle(fontSize: 12, color: p.sub)),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: HCard(
            p: p,
            radius: 26,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Column(children: [
              Row(children: [
                Expanded(child: Text(s.wakeTimes, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink))),
                Text(s.thisWeek, style: TextStyle(fontSize: 14, color: p.sub)),
              ]),
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 18,
                          height: max(8, 92 * bars[i].$1),
                          decoration: BoxDecoration(color: bars[i].$2, borderRadius: BorderRadius.circular(9)),
                        ),
                        const SizedBox(height: 6),
                        Text(s.dayMini[i], maxLines: 1, overflow: TextOverflow.visible, softWrap: false, style: TextStyle(fontSize: 10, color: p.sub)),
                      ]),
                    ),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: HCard(
            p: p,
            color: const Color(0xFF12162A),
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(14)),
                child: Svg(CatArt.crown(Colors.white, filled: true), width: 24, height: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(total > 0 && pct >= 70 ? s.greatJob : s.keepGoing,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  Text(total > 0 && pct >= 70 ? s.greatBody : s.keepBody, style: const TextStyle(fontSize: 12, color: Color(0xFFAEB8D4))),
                ]),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _Ring extends CustomPainter {
  final double v;
  final Color color, track;
  _Ring(this.v, this.color, this.track);
  @override
  void paint(Canvas c, Size s) {
    final center = s.center(Offset.zero);
    const r = 54.0;
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    c.drawCircle(center, r, base);
    if (v <= 0) return;
    c.drawArc(Rect.fromCircle(center: center, radius: r), -pi / 2, 2 * pi * v.clamp(0, 1), false,
        base
          ..color = color
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_Ring o) => o.v != v || o.color != color || o.track != track;
}
