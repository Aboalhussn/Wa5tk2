import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/alarm_item.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/cat.dart';
import '../widgets/common.dart';
import 'home_shell.dart';
import 'sound_picker_screen.dart';

String challengeName(Challenge c, S s) => switch (c) { Challenge.none => s.chNone, Challenge.math => s.chMath, Challenge.shake => s.chShake };

class SettingsScreen extends StatelessWidget {
  final VoidCallback onThemes;
  const SettingsScreen({super.key, required this.onThemes});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final chValue = st.defaultChallenge == Challenge.math
        ? '${s.chMath} · ${s.levels[st.difficulty]}'
        : challengeName(st.defaultChallenge, s);
    return ListView(
      padding: const EdgeInsets.only(bottom: kNavSpace),
      children: [
        GraffitiHeader(title: s.tabSettings, p: p),
        const SizedBox(height: 14),
        // بطاقة حبزبز
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            height: 96,
            decoration: BoxDecoration(color: const Color(0xFF0B0F22), borderRadius: BorderRadius.circular(26)),
            clipBehavior: Clip.antiAlias,
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _Wave(p.accent))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(22)),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.bottomCenter,
                    child: Transform.translate(offset: const Offset(0, 2), child: Svg(CatArt.tile(), width: 64, height: 56)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.appName, style: graffiti(28, Colors.white)),
                      Text(s.dreamBig, style: const TextStyle(fontSize: 13, color: Color(0xFFC9D1E6))),
                    ]),
                  ),
                  Svg(CatArt.crown(Colors.white), width: 28, height: 24),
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
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [
              SettingRow(
                p: p,
                first: true,
                icon: CupertinoIcons.music_note_2,
                title: s.soundVibe,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SoundSettingsScreen())),
              ),
              SettingRow(
                p: p,
                icon: CupertinoIcons.moon,
                title: s.snoozeLen,
                value: s.minutes(st.snoozeMinutes),
                onTap: () async {
                  final v = await showOptions<int>(context,
                      title: s.snoozeLen, cancel: s.cancel, options: [for (final m in [1, 5, 10, 15, 20]) (m, s.minutes(m))]);
                  if (v != null) st.setSnoozeMinutes(v);
                },
              ),
              SettingRow(
                p: p,
                icon: CupertinoIcons.function,
                title: s.defChallenge,
                value: chValue,
                onTap: () async {
                  final v = await showOptions<String>(context, title: s.defChallenge, cancel: s.cancel, options: [
                    ('none', s.chNone),
                    for (var i = 0; i < 3; i++) ('math$i', '${s.chMath} · ${s.levels[i]}'),
                    ('shake', s.chShake),
                  ]);
                  if (v == null) return;
                  if (v.startsWith('math')) {
                    st.setDefaultChallenge(Challenge.math);
                    st.setDifficulty(int.parse(v.substring(4)));
                  } else {
                    st.setDefaultChallenge(v == 'none' ? Challenge.none : Challenge.shake);
                  }
                },
              ),
              SettingRow(
                p: p,
                icon: CupertinoIcons.paintbrush,
                title: s.themeColor,
                onTap: onThemes,
                trailing: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: p.accent,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: p.card, spreadRadius: 3), BoxShadow(color: p.accent, spreadRadius: 5)],
                    ),
                  ),
                ),
              ),
              SettingRow(
                p: p,
                icon: CupertinoIcons.globe,
                title: s.language,
                value: s.langName,
                onTap: () async {
                  final v = await showOptions<String>(context, title: s.language, cancel: s.cancel, options: const [('ar', 'العربية'), ('en', 'English')]);
                  if (v != null) st.setLang(v);
                },
              ),
              SettingRow(
                p: p,
                icon: CupertinoIcons.info,
                title: s.about,
                value: 'v1.0',
                onTap: () => showCupertinoDialog<void>(
                  context: context,
                  barrierDismissible: true,
                  builder: (c) => CupertinoAlertDialog(
                    title: Text(s.appName, style: const TextStyle(fontFamily: kGraffiti, fontSize: 26)),
                    content: Text(s.aboutBody, style: const TextStyle(fontFamily: kUi)),
                    actions: [
                      CupertinoDialogAction(onPressed: () => Navigator.pop(c), child: Text(s.back, style: const TextStyle(fontFamily: kUi))),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(s.madeWith, style: TextStyle(fontSize: 13, color: p.sub)),
          const SizedBox(width: 6),
          const Icon(CupertinoIcons.heart_fill, color: Color(0xFFE8344A), size: 16, semanticLabel: '♥'),
          const SizedBox(width: 6),
          Text(s.byHabzbz, style: TextStyle(fontSize: 13, color: p.sub)),
        ]),
      ],
    );
  }
}

/// الصوت والاهتزاز
class SoundSettingsScreen extends StatelessWidget {
  const SoundSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    return Directionality(
      textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: ListView(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text('‹ ${s.back}', style: TextStyle(fontSize: 17, color: p.accent)),
                ),
              ),
            ),
            GraffitiHeader(title: s.soundVibe, p: p, size: 34),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: HCard(
                p: p,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(children: [
                  SettingRow(
                    p: p,
                    first: true,
                    icon: CupertinoIcons.music_note_2,
                    title: s.defaultSound,
                    value: st.defaultSound.name(st.ar),
                    onTap: () async {
                      final r = await Navigator.of(context)
                          .push<SoundRef>(MaterialPageRoute(builder: (_) => SoundPickerScreen(current: st.defaultSound)));
                      if (r != null) st.setDefaultSound(r);
                    },
                  ),
                  SettingRow(
                    p: p,
                    icon: CupertinoIcons.speaker_3,
                    title: s.fadeIn,
                    value: s.seconds(st.fadeSeconds),
                    onTap: () async {
                      final v = await showOptions<int>(context,
                          title: s.fadeIn, cancel: s.cancel, options: [for (final x in [0, 10, 30, 60]) (x, s.seconds(x))]);
                      if (v != null) st.setFade(v);
                    },
                  ),
                  SettingRow(
                    p: p,
                    icon: CupertinoIcons.clock,
                    title: s.timeFormat,
                    value: st.use24h ? s.h24 : s.h12,
                    onTap: () async {
                      final v = await showOptions<bool>(context, title: s.timeFormat, cancel: s.cancel, options: [(false, s.h12), (true, s.h24)]);
                      if (v != null) st.set24h(v);
                    },
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Wave extends CustomPainter {
  final Color accent;
  _Wave(this.accent);
  @override
  void paint(Canvas c, Size size) {
    final sx = size.width / 350, sy = size.height / 100;
    final path = Path()
      ..moveTo(-10 * sx, 90 * sy)
      ..cubicTo(60 * sx, 60 * sy, 120 * sx, 110 * sy, 200 * sx, 70 * sy)
      ..cubicTo(260 * sx, 40 * sy, 300 * sx, 80 * sy, 360 * sx, 50 * sy)
      ..lineTo(360 * sx, 100 * sy)
      ..lineTo(-10 * sx, 100 * sy)
      ..close();
    c.drawPath(path, Paint()..color = accent.withValues(alpha: 0.35));
  }

  @override
  bool shouldRepaint(_Wave o) => o.accent != accent;
}
