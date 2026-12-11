import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ThemeColor {
  final String id;
  final String nameAr;
  final String nameEn;
  final Color color;
  const ThemeColor(this.id, this.nameAr, this.nameEn, this.color);
}

/// ألوان حبزبز
const themeColors = <ThemeColor>[
  ThemeColor('blue', 'أزرق', 'Blue', Color(0xFF2F6BFF)),
  ThemeColor('green', 'أخضر', 'Green', Color(0xFF16A35B)),
  ThemeColor('red', 'أحمر', 'Red', Color(0xFFE8344A)),
  ThemeColor('orange', 'برتقالي', 'Orange', Color(0xFFF07A12)),
  ThemeColor('purple', 'بنفسجي', 'Purple', Color(0xFF7C4DFF)),
];

const String kUi = 'Plex';
const String kGraffiti = 'Lalezar';

String hex(Color c) {
  final v = c.toARGB32() & 0xFFFFFF;
  return '#${v.toRadixString(16).padLeft(6, '0')}';
}

/// ألوان الشاشات حسب الوضع الليلي ولون الثيم
class Palette {
  final Color accent;
  final bool dark;
  const Palette(this.accent, this.dark);

  // الليلي: كحلي غامق مثل المدينة بالليل. النهاري: رمادي كونكريت
  Color get bg => dark ? const Color(0xFF0A0E1C) : const Color(0xFFE9ECF2);
  Color get card => dark ? const Color(0xFF121831) : const Color(0xFFF7F8FB);
  Color get ink => dark ? const Color(0xFFEEF1F8) : const Color(0xFF12162A);
  Color get sub => dark ? const Color(0xFF9AA6C6) : const Color(0xFF5B6480);
  Color get faint => dark ? const Color(0xFF8E9AB8) : const Color(0xFF8A93AD);
  Color get sep => dark ? const Color(0x14FFFFFF) : const Color(0xFFE3E7F0);
  Color get iconBox => dark ? const Color(0xFF1B2347) : const Color(0xFFE3E7F0);
  Color get segTrack => dark ? const Color(0xFF141B38) : const Color(0xFFDCE0E9);
  Color get segThumb => dark ? const Color(0xFF26305A) : Colors.white;
  Color get toggleOff => dark ? const Color(0xFF3A4363) : const Color(0xFFC5CBD8);
  Color get tileOff => dark ? const Color(0xFF2A3150) : const Color(0xFFC5CBD8);
  Color get nav => dark ? const Color(0xF0121831) : Colors.white;
  Color get city => dark ? const Color(0xFF0F1530) : const Color(0xFFDCE0E9);
  List<BoxShadow> get cardShadow => dark
      ? const []
      : const [BoxShadow(color: Color(0x0F12162A), blurRadius: 24, offset: Offset(0, 8))];
  Border? get cardBorder => dark ? Border.all(color: const Color(0x0FFFFFFF)) : null;

  // شاشات المنبه دائماً غامقة
  static const ringBg = Color(0xFF070A16);
  static const ringCard = Color(0xFF111836);
  static const ringKey = Color(0xFF141B38);
  static const ringKeyAlt = Color(0xFF0E1430);
  static const ringInk = Color(0xFFF2F4FA);
  static const ringSub = Color(0xFFAEB8D4);
}

TextStyle graffiti(double size, Color color) => TextStyle(fontFamily: kGraffiti, fontSize: size, height: 1.1, color: color);

TextStyle clockText(double size, Color color) =>
    TextStyle(fontFamily: kUi, fontSize: size, fontWeight: FontWeight.w700, height: 1.05, letterSpacing: -size * 0.025, color: color);

ThemeData buildTheme(Palette p) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: p.dark ? Brightness.dark : Brightness.light,
    fontFamily: kUi,
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: p.accent, brightness: p.dark ? Brightness.dark : Brightness.light, primary: p.accent),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink, fontFamily: kUi),
    cupertinoOverrideTheme: CupertinoThemeData(primaryColor: p.accent, brightness: p.dark ? Brightness.dark : Brightness.light),
  );
}
