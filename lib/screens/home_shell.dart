import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'alarms_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'themes_screen.dart';

/// مسافة تحت المحتوى حتى ما يختفي ورا الشريط العائم
const double kNavSpace = 120;

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  int tab = 0;
  void go(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final items = [
      (CupertinoIcons.alarm, s.tabAlarms),
      (CupertinoIcons.chart_bar_alt_fill, s.tabStats),
      (CupertinoIcons.paintbrush, s.tabThemes),
      (CupertinoIcons.gear_alt, s.tabSettings),
    ];
    final pages = [const AlarmsScreen(), const StatsScreen(), const ThemesScreen(), SettingsScreen(onThemes: () => go(2))];
    return Directionality(
      textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        extendBody: true,
        body: SafeArea(bottom: false, child: IndexedStack(index: tab, children: pages)),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: p.nav,
              borderRadius: BorderRadius.circular(26),
              border: p.dark ? Border.all(color: const Color(0x0FFFFFFF)) : null,
              boxShadow: [BoxShadow(color: p.dark ? const Color(0x80000000) : const Color(0x2412162A), blurRadius: 40, offset: const Offset(0, 16))],
            ),
            child: Row(children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == tab,
                    label: items[i].$2,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => go(i),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(items[i].$1, size: 24, color: i == tab ? p.accent : p.sub),
                        const SizedBox(height: 4),
                        ExcludeSemantics(
                          child: Text(items[i].$2,
                              style: TextStyle(
                                  fontSize: 11, fontWeight: i == tab ? FontWeight.w700 : FontWeight.w500, color: i == tab ? p.accent : p.sub)),
                        ),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
