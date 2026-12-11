import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/alarm_item.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/cat.dart';
import '../widgets/common.dart';
import 'edit_alarm_screen.dart';
import 'home_shell.dart';

class AlarmsScreen extends StatefulWidget {
  const AlarmsScreen({super.key});
  @override
  State<AlarmsScreen> createState() => _AlarmsScreenState();
}

class _AlarmsScreenState extends State<AlarmsScreen> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _open(AlarmItem? a) =>
      Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => EditAlarmScreen(alarm: a)));

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final next = st.nextAlarm;
    var sub = s.noUpcoming;
    if (next != null) {
      final d = next.nextFire().difference(DateTime.now());
      sub = s.nextIn(d.inHours, d.inMinutes % 60);
    }
    return Stack(children: [
      Positioned.fill(child: CityBackdrop(p: p)),
      ListView(
        padding: const EdgeInsets.only(bottom: kNavSpace),
        children: [
          GraffitiHeader(
            title: s.tabAlarms,
            sub: sub,
            p: p,
            trailing: Semantics(
              button: true,
              label: s.addAlarm,
              child: GestureDetector(
                onTap: () => _open(null),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: p.accent,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10))],
                  ),
                  child: const Icon(CupertinoIcons.add, color: Colors.white, size: 24),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (st.alarms.isEmpty)
            Padding(
              padding: const EdgeInsets.all(28),
              child: Text(s.noAlarms, textAlign: TextAlign.center, style: TextStyle(color: p.sub, fontSize: 15)),
            ),
          for (final a in st.alarms)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Dismissible(
                key: ValueKey('alarm-${a.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  decoration: BoxDecoration(color: const Color(0xFFE8344A), borderRadius: BorderRadius.circular(24)),
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: const Icon(CupertinoIcons.delete, color: Colors.white),
                ),
                onDismissed: (_) => st.remove(a),
                child: _AlarmCard(a: a, onTap: () => _open(a)),
              ),
            ),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Svg(CatArt.sleeping(p.dark ? const Color(0xFF141A35) : const Color(0xFFD3D8E3), p.dark ? const Color(0xFF5E6A8A) : const Color(0xFF8A93AD)),
                width: 92, height: 78),
            const SizedBox(width: 12),
            Text(s.catSleeping, style: TextStyle(fontSize: 13, height: 1.6, color: p.dark ? const Color(0xFF5E6A8A) : p.sub)),
          ]),
        ],
      ),
    ]);
  }
}

class _AlarmCard extends StatelessWidget {
  final AlarmItem a;
  final VoidCallback onTap;
  const _AlarmCard({required this.a, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final (time, ampm) = st.fmt(a.hour, a.minute);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: a.enabled ? 1 : 0.72,
        child: HCard(
          p: p,
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: a.enabled ? p.accent : p.tileOff, borderRadius: BorderRadius.circular(18)),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.bottomCenter,
              child: Transform.translate(offset: const Offset(0, 4), child: Svg(CatArt.tile(), width: 64, height: 56)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  Directionality(textDirection: TextDirection.ltr, child: Text(time, style: clockText(32, p.ink))),
                  if (ampm.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Text(ampm, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.sub)),
                  ],
                ]),
                Text(st.daysLabel(a.days),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: p.dark ? const Color(0xFFC9D1E6) : p.ink)),
                Text(a.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: p.faint)),
              ]),
            ),
            HSwitch(value: a.enabled, p: p, onChanged: (v) => st.toggle(a, v)),
          ]),
        ),
      ),
    );
  }
}
