import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/alarm_item.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'sound_picker_screen.dart';

class EditAlarmScreen extends StatefulWidget {
  final AlarmItem? alarm;
  const EditAlarmScreen({super.key, this.alarm});
  @override
  State<EditAlarmScreen> createState() => _EditAlarmScreenState();
}

class _EditAlarmScreenState extends State<EditAlarmScreen> {
  late AlarmItem a;
  late TextEditingController label;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    final st = AppScope.read(context);
    final now = DateTime.now().add(const Duration(minutes: 1));
    a = widget.alarm?.copy() ??
        AlarmItem(
          id: st.nextId(),
          hour: now.hour,
          minute: now.minute,
          label: st.s.defaultLabel,
          days: {},
          enabled: true,
          sound: st.defaultSound,
          snoozeMinutes: st.snoozeMinutes,
          challenge: st.defaultChallenge,
        );
    label = TextEditingController(text: a.label);
  }

  @override
  void dispose() {
    label.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final st = AppScope.read(context);
    a.label = label.text.trim().isEmpty ? st.s.defaultLabel : label.text.trim();
    a.enabled = true;
    await st.upsert(a);
    if (mounted) Navigator.of(context).pop();
  }

  String _chName(Challenge c, S s) => switch (c) { Challenge.none => s.chNone, Challenge.math => s.chMath, Challenge.shake => s.chShake };

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final order = List.generate(7, (i) => ((st.weekStart - 1 + i) % 7) + 1);

    return Directionality(
      textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                child: Row(children: [
                  SizedBox(
                    width: 64,
                    child: GestureDetector(
                        onTap: () => Navigator.pop(context), child: Text(s.cancel, style: TextStyle(fontSize: 17, color: p.sub))),
                  ),
                  Expanded(
                    child: Text(widget.alarm == null ? s.newAlarm : s.editAlarm,
                        textAlign: TextAlign.center, style: graffiti(26, p.ink)),
                  ),
                  SizedBox(
                    width: 64,
                    child: GestureDetector(
                      onTap: _save,
                      child: Text(s.save, textAlign: TextAlign.end, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.accent)),
                    ),
                  ),
                ]),
              ),
              // عجلة الوقت مثل الآيفون
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: HCard(
                  p: p,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  radius: 28,
                  child: SizedBox(
                    height: 216,
                    child: CupertinoTheme(
                      data: CupertinoThemeData(
                        brightness: p.dark ? Brightness.dark : Brightness.light,
                        textTheme: CupertinoTextThemeData(
                          dateTimePickerTextStyle: TextStyle(fontFamily: kUi, fontSize: 24, fontWeight: FontWeight.w600, color: p.ink),
                        ),
                      ),
                      child: CupertinoDatePicker(
                        mode: CupertinoDatePickerMode.time,
                        use24hFormat: st.use24h,
                        initialDateTime: DateTime(2026, 1, 1, a.hour, a.minute),
                        onDateTimeChanged: (d) {
                          a.hour = d.hour;
                          a.minute = d.minute;
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 8),
                child: Text(s.repeat, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.sub)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: HCard(
                  p: p,
                  padding: const EdgeInsets.all(12),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    for (final d in order)
                      Semantics(
                        button: true,
                        selected: a.days.contains(d),
                        label: s.dayShort[st.dayIndex(d)],
                        child: GestureDetector(
                          onTap: () => setState(() => a.days.contains(d) ? a.days.remove(d) : a.days.add(d)),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: a.days.contains(d) ? p.accent : p.iconBox, shape: BoxShape.circle),
                            child: ExcludeSemantics(
                              child: Text(s.dayLetters[st.dayIndex(d)],
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: a.days.contains(d) ? Colors.white : p.ink)),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: HCard(
                  p: p,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(color: p.iconBox, borderRadius: BorderRadius.circular(11)),
                          child: Icon(CupertinoIcons.tag, size: 18, color: p.ink),
                        ),
                        const SizedBox(width: 14),
                        Text(s.label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.ink)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: label,
                            textAlign: TextAlign.end,
                            style: TextStyle(fontSize: 15, color: p.sub),
                            cursorColor: p.accent,
                            decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 18)),
                          ),
                        ),
                      ]),
                    ),
                    SettingRow(
                      p: p,
                      icon: CupertinoIcons.music_note_2,
                      title: s.sound,
                      value: a.sound.name(st.ar),
                      onTap: () async {
                        final r = await Navigator.of(context).push<SoundRef>(MaterialPageRoute(builder: (_) => SoundPickerScreen(current: a.sound)));
                        if (r != null) setState(() => a.sound = r);
                      },
                    ),
                    SettingRow(
                      p: p,
                      icon: CupertinoIcons.moon,
                      title: s.snooze,
                      value: s.minutes(a.snoozeMinutes),
                      onTap: () async {
                        final v = await showOptions<int>(context,
                            title: s.snooze, cancel: s.cancel, options: [for (final m in [1, 5, 10, 15, 20]) (m, s.minutes(m))]);
                        if (v != null) setState(() => a.snoozeMinutes = v);
                      },
                    ),
                    SettingRow(
                      p: p,
                      icon: CupertinoIcons.device_phone_portrait,
                      title: s.vibrate,
                      trailing: HSwitch(value: a.vibrate, p: p, onChanged: (v) => setState(() => a.vibrate = v)),
                    ),
                    SettingRow(
                      p: p,
                      icon: CupertinoIcons.function,
                      title: s.challenge,
                      value: _chName(a.challenge, s),
                      onTap: () async {
                        final v = await showOptions<Challenge>(context,
                            title: s.challenge, cancel: s.cancel, options: [for (final c in Challenge.values) (c, _chName(c, s))]);
                        if (v != null) setState(() => a.challenge = v);
                      },
                    ),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
                child: Text(s.soundHint, style: TextStyle(fontSize: 12, height: 1.5, color: p.faint)),
              ),
              if (widget.alarm != null) ...[
                const SizedBox(height: 26),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: () async {
                      await st.remove(widget.alarm!);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: HCard(
                      p: p,
                      child: Center(
                        child: Text(s.delete, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFE8344A))),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
