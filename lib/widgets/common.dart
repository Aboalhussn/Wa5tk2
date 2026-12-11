import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// العنوان الكبير بخط الگرافيتي
class GraffitiHeader extends StatelessWidget {
  final String title;
  final String? sub;
  final Palette p;
  final Widget? trailing;
  final double size;
  const GraffitiHeader({super.key, required this.title, required this.p, this.sub, this.trailing, this.size = 42});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: graffiti(size, p.ink)),
              if (sub != null) Text(sub!, style: TextStyle(fontSize: 14, color: p.sub)),
            ]),
          ),
          if (trailing != null) trailing!,
        ]),
      );
}

/// كارت بزوايا مدوّرة
class HCard extends StatelessWidget {
  final Palette p;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  const HCard({super.key, required this.p, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 24, this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? p.card,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: color == null ? p.cardShadow : null,
          border: color == null ? p.cardBorder : null,
        ),
        child: child,
      );
}

/// مفتاح تشغيل
class HSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Palette p;
  const HSwitch({super.key, required this.value, required this.onChanged, required this.p});
  @override
  Widget build(BuildContext context) => CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: p.accent,
        inactiveTrackColor: p.toggleOff,
      );
}

/// سطر إعدادات: أيقونة بمربع + عنوان + قيمة + سهم
class SettingRow extends StatelessWidget {
  final Palette p;
  final IconData icon;
  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool first;
  const SettingRow({super.key, required this.p, required this.icon, required this.title, this.value, this.trailing, this.onTap, this.first = false});
  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(border: first ? null : Border(top: BorderSide(color: p.sep))),
        child: Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: p.iconBox, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 18, color: p.ink),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.ink))),
          if (value != null) Flexible(child: Text(value!, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: p.sub))),
          if (trailing != null) trailing!,
          if (onTap != null && trailing == null) ...[
            const SizedBox(width: 6),
            Icon(rtl ? CupertinoIcons.chevron_left : CupertinoIcons.chevron_right, size: 16, color: p.faint),
          ],
        ]),
      ),
    );
  }
}

/// شريط اختيار مثل تصميم الإحصائيات
class HSegmented<T> extends StatelessWidget {
  final Palette p;
  final Map<T, String> items;
  final T value;
  final ValueChanged<T> onChanged;
  const HSegmented({super.key, required this.p, required this.items, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: p.segTrack, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          for (final e in items.entries)
            Expanded(
              child: Semantics(
                selected: e.key == value,
                button: true,
                child: GestureDetector(
                  onTap: () => onChanged(e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: e.key == value ? p.segThumb : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: e.key == value ? const [BoxShadow(color: Color(0x1A12162A), blurRadius: 8, offset: Offset(0, 2))] : null,
                    ),
                    child: Text(e.value,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: e.key == value ? p.ink : p.sub)),
                  ),
                ),
              ),
            ),
        ]),
      );
}

/// القائمة السفلية بأسلوب الآيفون
Future<T?> showOptions<T>(BuildContext context, {required String title, required List<(T, String)> options, required String cancel}) {
  return showCupertinoModalPopup<T>(
    context: context,
    builder: (c) => CupertinoActionSheet(
      title: Text(title, style: const TextStyle(fontFamily: kUi)),
      actions: [
        for (final o in options)
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(c, o.$1),
            child: Text(o.$2, style: const TextStyle(fontFamily: kUi)),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(c),
        child: Text(cancel, style: const TextStyle(fontFamily: kUi)),
      ),
    ),
  );
}

/// المدينة بالخلفية
class CityBackdrop extends StatelessWidget {
  final Palette p;
  const CityBackdrop({super.key, required this.p});
  @override
  Widget build(BuildContext context) => IgnorePointer(child: CustomPaint(size: Size.infinite, painter: _City(p)));
}

class _City extends CustomPainter {
  final Palette p;
  _City(this.p);
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 390;
    final paint = Paint()..color = p.city;
    for (final r in const [
      [0.0, 120.0, 40.0, 200.0],
      [330.0, 80.0, 60.0, 240.0],
      [290.0, 150.0, 34.0, 170.0],
    ]) {
      canvas.drawRect(Rect.fromLTWH(r[0] * sx, r[1], r[2] * sx, r[3]), paint);
    }
    final stroke = Paint()
      ..color = p.accent.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(250 * sx, 40)
      ..cubicTo(300 * sx, 30, 360 * sx, 60, 400 * sx, 50);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(_City o) => o.p.accent != p.accent || o.p.dark != p.dark;
}
