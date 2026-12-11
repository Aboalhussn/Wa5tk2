import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/alarm_item.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SoundPickerScreen extends StatefulWidget {
  final SoundRef current;
  const SoundPickerScreen({super.key, required this.current});
  @override
  State<SoundPickerScreen> createState() => _SoundPickerScreenState();
}

class _SoundPickerScreenState extends State<SoundPickerScreen> {
  static const _channel = MethodChannel('wa5tk/ringtone');
  final _player = AudioPlayer();
  late SoundRef sel = widget.current;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _preview(SoundRef s) async {
    await _player.stop();
    if (s.kind == 'asset') {
      await _player.play(AssetSource(s.path.replaceFirst('assets/', '')));
    } else {
      await _player.play(DeviceFileSource(s.path));
    }
  }

  void _choose(SoundRef s) {
    setState(() => sel = s);
    _preview(s);
  }

  Future<void> _pickRingtone() async {
    try {
      final r = await _channel.invokeMapMethod<String, String>('pickRingtone');
      if (r == null || r['path'] == null) return;
      final title = r['title'] ?? 'Ringtone';
      _choose(SoundRef('file', r['path']!, title, title));
    } on PlatformException catch (_) {}
  }

  Future<void> _pickFile() async {
    try {
      final r = await _channel.invokeMapMethod<String, String>('pickAudioFile');
      if (r == null || r['path'] == null) return;
      final title = r['title'] ?? 'Audio';
      _choose(SoundRef('file', r['path']!, title, title));
    } on PlatformException catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final custom = sel.kind == 'file';
    Widget check(bool on) => on ? Icon(CupertinoIcons.checkmark_alt, color: p.accent, size: 22) : const SizedBox(width: 22);
    Widget section(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(32, 18, 32, 8),
          child: Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.sub)),
        );
    Widget group(List<Widget> rows) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: HCard(p: p, padding: const EdgeInsets.symmetric(vertical: 4), child: Column(children: rows)),
        );
    return Directionality(
      textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) Navigator.of(context).pop(sel);
        },
        child: Scaffold(
          backgroundColor: p.bg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 40),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(sel),
                      child: Text('‹ ${s.back}', style: TextStyle(fontSize: 17, color: p.accentText)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: Text(s.sound, style: graffiti(38, p.ink)),
                ),
                section(s.appSounds),
                group([
                  for (var i = 0; i < appSounds.length; i++)
                    SettingRow(
                        p: p,
                        first: i == 0,
                        icon: CupertinoIcons.music_note,
                        title: appSounds[i].name(st.ar),
                        trailing: check(sel == appSounds[i]),
                        onTap: () => _choose(appSounds[i])),
                ]),
                section(s.phoneRingtones),
                group([SettingRow(p: p, first: true, icon: CupertinoIcons.bell, title: s.pickRingtone, onTap: _pickRingtone)]),
                section(s.fromDevice),
                group([SettingRow(p: p, first: true, icon: CupertinoIcons.folder, title: s.pickFile, onTap: _pickFile)]),
                if (custom) ...[
                  section(s.chosen),
                  group([SettingRow(p: p, first: true, icon: CupertinoIcons.music_note_2, title: sel.name(st.ar), trailing: check(true), onTap: () => _preview(sel))]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
