import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/strings.dart';
import '../models/alarm_item.dart';
import '../services/alarm_service.dart';
import '../theme/app_theme.dart';

/// سجل كل مرة رن بيها المنبه، حتى نطلع الإحصائيات
class WakeRecord {
  final DateTime scheduled;
  final DateTime dismissed;
  final int snoozes;
  const WakeRecord(this.scheduled, this.dismissed, this.snoozes);
  bool get onTime => snoozes == 0 && dismissed.difference(scheduled).inMinutes <= 10;
  Map<String, dynamic> toJson() => {'s': scheduled.millisecondsSinceEpoch, 'd': dismissed.millisecondsSinceEpoch, 'n': snoozes};
  factory WakeRecord.fromJson(Map<String, dynamic> j) => WakeRecord(
      DateTime.fromMillisecondsSinceEpoch(j['s'] as int), DateTime.fromMillisecondsSinceEpoch(j['d'] as int), j['n'] as int);
}

class AppState extends ChangeNotifier {
  late SharedPreferences _p;

  int themeIndex = 0;
  bool dark = true;
  bool animations = true;
  String lang = 'ar';
  bool use24h = false;
  int weekStart = DateTime.saturday;
  int snoozeMinutes = 5;
  Challenge defaultChallenge = Challenge.math;
  int difficulty = 1; // 0 سهل، 1 متوسط، 2 صعب
  SoundRef defaultSound = appSounds.first;
  int fadeSeconds = 30;
  List<AlarmItem> alarms = [];
  List<WakeRecord> history = [];

  /// عدد الغفوات للمنبه الحالي ووقته الأصلي
  final Map<int, int> _snoozes = {};
  final Map<int, DateTime> _original = {};

  Palette get palette => Palette(themeColors[themeIndex].color, dark);
  S get s => S(lang);
  bool get ar => lang == 'ar';

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    themeIndex = (_p.getInt('theme') ?? 0).clamp(0, themeColors.length - 1);
    dark = _p.getBool('dark') ?? true;
    animations = _p.getBool('anim') ?? true;
    lang = _p.getString('lang') ?? 'ar';
    use24h = _p.getBool('24h') ?? false;
    weekStart = _p.getInt('weekStart') ?? DateTime.saturday;
    snoozeMinutes = _p.getInt('snooze') ?? 5;
    difficulty = _p.getInt('difficulty') ?? 1;
    fadeSeconds = _p.getInt('fade') ?? 30;
    defaultChallenge = Challenge.values.firstWhere((c) => c.name == _p.getString('challenge'), orElse: () => Challenge.math);
    final ds = _p.getString('defaultSound');
    if (ds != null) defaultSound = SoundRef.fromJson(jsonDecode(ds) as Map<String, dynamic>);
    final h = _p.getString('history');
    if (h != null) {
      history = (jsonDecode(h) as List).map((e) => WakeRecord.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    }
    final raw = _p.getString('alarms');
    if (raw != null) {
      alarms = (jsonDecode(raw) as List).map((e) => AlarmItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } else {
      alarms = [
        AlarmItem(id: 1, hour: 7, minute: 0, label: 'دوام الصبح', days: {7, 1, 2, 3, 4}, enabled: true, sound: defaultSound),
        AlarmItem(id: 2, hour: 15, minute: 30, label: 'وقت الدراسة', days: {1, 2, 3, 4, 5, 6, 7}, enabled: false, sound: defaultSound),
        AlarmItem(id: 3, hour: 20, minute: 15, label: 'وقت الراحة', days: {5, 6}, enabled: false, sound: defaultSound, challenge: Challenge.none),
      ];
      await _saveAlarms();
      for (final a in alarms) {
        await _schedule(a);
      }
    }
  }

  // ---------- الإعدادات ----------
  void _set(void Function() f) {
    f();
    notifyListeners();
  }

  void setTheme(int i) => _set(() {
        themeIndex = i;
        _p.setInt('theme', i);
      });
  void setDark(bool v) => _set(() {
        dark = v;
        _p.setBool('dark', v);
      });
  void setAnimations(bool v) => _set(() {
        animations = v;
        _p.setBool('anim', v);
      });
  void setLang(String v) => _set(() {
        lang = v;
        _p.setString('lang', v);
      });
  void set24h(bool v) => _set(() {
        use24h = v;
        _p.setBool('24h', v);
      });
  void setDifficulty(int v) => _set(() {
        difficulty = v;
        _p.setInt('difficulty', v);
      });
  void setDefaultChallenge(Challenge c) => _set(() {
        defaultChallenge = c;
        _p.setString('challenge', c.name);
      });
  void setDefaultSound(SoundRef s) => _set(() {
        defaultSound = s;
        _p.setString('defaultSound', jsonEncode(s.toJson()));
      });

  Future<void> setSnoozeMinutes(int m) async {
    snoozeMinutes = m;
    await _p.setInt('snooze', m);
    for (final a in alarms) {
      a.snoozeMinutes = m;
    }
    await _saveAlarms();
    notifyListeners();
  }

  Future<void> setFade(int sec) async {
    fadeSeconds = sec;
    await _p.setInt('fade', sec);
    for (final a in alarms) {
      await _schedule(a);
    }
    notifyListeners();
  }

  // ---------- المنبهات ----------
  int nextId() => alarms.isEmpty ? 1 : alarms.map((a) => a.id).reduce((a, b) => a > b ? a : b) + 1;

  int baseId(int id) => id >= AlarmService.snoozeOffset && id != AlarmService.timerId ? id - AlarmService.snoozeOffset : id;

  AlarmItem? byId(int id) {
    final b = baseId(id);
    for (final a in alarms) {
      if (a.id == b) return a;
    }
    return null;
  }

  Future<void> upsert(AlarmItem a) async {
    final i = alarms.indexWhere((x) => x.id == a.id);
    if (i >= 0) {
      alarms[i] = a;
    } else {
      alarms.add(a);
    }
    alarms.sort((x, y) => (x.hour * 60 + x.minute).compareTo(y.hour * 60 + y.minute));
    await _saveAlarms();
    await _schedule(a);
    notifyListeners();
  }

  Future<void> toggle(AlarmItem a, bool on) async {
    a.enabled = on;
    await _saveAlarms();
    await _schedule(a);
    notifyListeners();
  }

  Future<void> remove(AlarmItem a) async {
    alarms.removeWhere((x) => x.id == a.id);
    await AlarmService.stop(a.id);
    await AlarmService.stop(a.id + AlarmService.snoozeOffset);
    await _saveAlarms();
    notifyListeners();
  }

  /// أول ما يرن: نحفظ وقته الأصلي حتى نحسب الإحصائيات
  void noteRinging(int id, DateTime at) {
    _original.putIfAbsent(baseId(id), () => at);
  }

  /// بعد ما ينطفى: نسجل الگعدة، ونحجز الجاي إذا يتكرر
  Future<void> afterRing(int ringingId) async {
    await AlarmService.stop(ringingId);
    final b = baseId(ringingId);
    final orig = _original.remove(b);
    final sn = _snoozes.remove(b) ?? 0;
    if (orig != null) {
      history.add(WakeRecord(orig, DateTime.now(), sn));
      if (history.length > 400) history.removeRange(0, history.length - 400);
      await _p.setString('history', jsonEncode(history.map((e) => e.toJson()).toList()));
    }
    final a = byId(ringingId);
    if (a == null) return;
    if (a.days.isEmpty) {
      a.enabled = false;
      await _saveAlarms();
    }
    await _schedule(a);
    notifyListeners();
  }

  Future<void> snooze(int ringingId) async {
    await AlarmService.stop(ringingId);
    final b = baseId(ringingId);
    _snoozes[b] = (_snoozes[b] ?? 0) + 1;
    final a = byId(ringingId);
    if (a == null) return;
    await AlarmService.snooze(a, fadeSeconds: fadeSeconds.toDouble(), stopLabel: s.dismiss);
    if (a.days.isNotEmpty) await _schedule(a);
  }

  AlarmItem? get nextAlarm {
    AlarmItem? best;
    DateTime? bt;
    for (final a in alarms.where((a) => a.enabled)) {
      final t = a.nextFire();
      if (bt == null || t.isBefore(bt)) {
        bt = t;
        best = a;
      }
    }
    return best;
  }

  Future<void> _schedule(AlarmItem a) => AlarmService.schedule(a, fadeSeconds: fadeSeconds.toDouble(), stopLabel: s.dismiss);
  Future<void> _saveAlarms() => _p.setString('alarms', jsonEncode(alarms.map((a) => a.toJson()).toList()));

  // ---------- تنسيق ----------
  String two(int n) => n.toString().padLeft(2, '0');

  (String, String) fmt(int h, int m) {
    if (use24h) return ('${two(h)}:${two(m)}', '');
    final hh = h % 12 == 0 ? 12 : h % 12;
    return ('$hh:${two(m)}', h < 12 ? s.am : s.pm);
  }

  int dayIndex(int weekday) => (weekday % 7 + 1) % 7; // السبت = 0

  String daysLabel(Set<int> days) {
    if (days.isEmpty) return s.once;
    if (days.length == 7) return s.everyday;
    if (days.length == 5 && days.containsAll({7, 1, 2, 3, 4})) return s.weekdays;
    if (days.length == 2 && days.containsAll({5, 6})) return s.weekend;
    final order = List.generate(7, (i) => ((weekStart - 1 + i) % 7) + 1);
    return order.where(days.contains).map((d) => s.dayShort[dayIndex(d)]).join(s.ar ? '، ' : ', ');
  }

  String dateLabel(DateTime d) => '${s.weekdayNames[d.weekday - 1]}، ${d.day} ${s.monthNames[d.month - 1]}';
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
