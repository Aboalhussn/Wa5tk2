/// نصوص حبزبز بالعراقي والإنكليزي
class S {
  final String lang;
  const S(this.lang);
  bool get ar => lang == 'ar';
  String _t(String a, String e) => ar ? a : e;

  String get appName => _t('حبزبز', 'Habzbz');
  String get tabAlarms => _t('المنبهات', 'Alarms');
  String get tabStats => _t('الإحصائيات', 'Stats');
  String get tabThemes => _t('الثيمات', 'Themes');
  String get tabSettings => _t('الإعدادات', 'Settings');

  String get am => _t('ص', 'AM');
  String get pm => _t('م', 'PM');
  String nextIn(int h, int m) => ar ? 'المنبه الجاي بعد $h ساعات و$m دقيقة' : 'Next alarm in ${h}h ${m}m';
  String get noUpcoming => _t('ماكو منبه شغّال', 'No alarm on');
  String get addAlarm => _t('إضافة منبه', 'Add alarm');
  String get catSleeping => _t('حبزبز نايم هسه…\nبس يكعدك بالوقت', 'Habzbz is napping…\nbut he’ll wake you on time');
  String get noAlarms => _t('ماكو منبهات بعد، دوس + وضيف واحد', 'No alarms yet — tap + to add one');
  String get once => _t('مرة وحدة', 'Once');
  String get everyday => _t('كل يوم', 'Every day');
  String get weekdays => _t('الأحد – الخميس', 'Sun – Thu');
  String get weekend => _t('الجمعة والسبت', 'Fri & Sat');
  List<String> get dayLetters => ar ? ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'] : ['S', 'S', 'M', 'T', 'W', 'T', 'F'];
  List<String> get dayShort => ar
      ? ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة']
      : ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  List<String> get dayMini => ar ? ['سبت', 'أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة'] : ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  List<String> get weekdayNames => ar
      ? ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد']
      : ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  List<String> get monthNames => ar
      ? ['كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول']
      : ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  // تعديل منبه
  String get newAlarm => _t('منبه جديد', 'New alarm');
  String get editAlarm => _t('تعديل المنبه', 'Edit alarm');
  String get cancel => _t('إلغاء', 'Cancel');
  String get save => _t('حفظ', 'Save');
  String get repeat => _t('التكرار', 'Repeat');
  String get label => _t('الاسم', 'Label');
  String get defaultLabel => _t('منبه', 'Alarm');
  String get sound => _t('النغمة', 'Sound');
  String get snooze => _t('الغفوة', 'Snooze');
  String minutes(int m) => ar ? '$m دقايق' : '$m min';
  String get vibrate => _t('اهتزاز', 'Vibrate');
  String get challenge => _t('تحدي الإطفاء', 'Dismiss challenge');
  String get chNone => _t('بدون', 'None');
  String get chMath => _t('مسألة حساب', 'Math');
  String get chShake => _t('هزّ التلفون', 'Shake');
  String get delete => _t('حذف المنبه', 'Delete alarm');
  String get soundHint => _t('من أصوات التطبيق، أو نغمات التلفون، أو أي أغنية بجهازك.', 'App sounds, phone ringtones, or any song on your device.');

  // الرنين
  String get dismiss => _t('إطفاء', 'Dismiss');
  String get getUp => _t('گوم يا بطل!', 'Get up, champ!');
  String snoozeFor(int m) => ar ? 'غفوة $m دقايق' : 'Snooze $m min';
  String get needMath => _t('للإطفاء لازم تحل مسألة حساب صغيرة', 'Solve a quick sum to dismiss');
  String get needShake => _t('للإطفاء لازم تهز التلفون', 'Shake your phone to dismiss');
  String get wakeBrain => _t('صحصح دماغك', 'Wake your brain');
  String get solveIt => _t('حل المسألة حتى يسكت المنبه', 'Solve it to silence the alarm');
  String get stillRinging => _t('بعده يرن', 'Still ringing');
  String get wrong => _t('غلط! جرّب مرة لخ', 'Wrong! Try again');
  String get clear => _t('مسح', 'Clear');
  String get confirm => _t('تأكيد', 'OK');
  String get rightTitle => _t('صح! صباح الخير', 'Correct! Good morning');
  String get rightBody => _t('سكت المنبه. هسه دماغك صاحي، يلا انطلق.', 'Alarm stopped. Your brain is awake — off you go.');
  String get backToAlarms => _t('رجوع للمنبهات', 'Back to alarms');
  String get shakeTitle => _t('هزّه هزّة!', 'Shake it!');
  String get shakeBody => _t('هزّ التلفون لحد ما يتعبى الشريط', 'Shake until the bar fills');

  // الثيمات
  String get themesSub => _t('اختار المزاج مالتك', 'Pick your vibe');
  String get currentTheme => _t('الثيم الحالي', 'Current theme');
  String get darkMode => _t('الوضع الليلي', 'Dark mode');
  String get animations => _t('الحركات', 'Animations');
  String get stayFresh => _t('خلّيك فريش', 'Stay fresh');

  // الإحصائيات
  String get statsSub => _t('شكد كنت ملتزم بالگعدة', 'How well you got up');
  String get week => _t('أسبوع', 'Week');
  String get month => _t('شهر', 'Month');
  String get year => _t('سنة', 'Year');
  String get onTime => _t('بالوقت', 'On time');
  String get alarmsMet => _t('منبه گعدت عليه', 'Alarms you got up for');
  String get avgWake => _t('معدل وقت الگعدة', 'Average wake time');
  String get wakeTimes => _t('وقت الگعدة', 'Wake-up time');
  String get thisWeek => _t('هذا الأسبوع', 'This week');
  String get greatJob => _t('عاشت إيدك!', 'Great job!');
  String get greatBody => _t('كنت ملتزم، كمّل هيج', 'You’ve been consistent — keep it up');
  String get keepGoing => _t('يلا نبدي!', 'Let’s go!');
  String get keepBody => _t('من تگعد على منبهاتك تطلع أرقامك هنا', 'Your numbers show up once you start waking up');

  // الإعدادات
  String get dreamBig => _t('احلم بكبر', 'Dream big');
  String get soundVibe => _t('الصوت والاهتزاز', 'Sound & vibration');
  String get snoozeLen => _t('مدة الغفوة', 'Snooze duration');
  String get defChallenge => _t('تحدي الإطفاء', 'Dismiss challenge');
  String get themeColor => _t('لون الثيم', 'Theme colour');
  String get language => _t('اللغة', 'Language');
  String get langName => _t('العربية', 'English');
  String get about => _t('حول التطبيق', 'About');
  String get madeWith => _t('معمول بـ', 'Made with');
  String get byHabzbz => _t('من حبزبز', 'by Habzbz');
  String get defaultSound => _t('النغمة الافتراضية', 'Default sound');
  String get fadeIn => _t('تعلية الصوت بالتدريج', 'Gradual volume');
  String seconds(int s) => s == 0 ? _t('بدون', 'Off') : (ar ? '$s ثانية' : '$s sec');
  String get timeFormat => _t('صيغة الوقت', 'Time format');
  String get h12 => _t('١٢ ساعة', '12-hour');
  String get h24 => _t('٢٤ ساعة', '24-hour');
  String get difficulty => _t('الصعوبة', 'Difficulty');
  List<String> get levels => ar ? ['سهل', 'متوسط', 'صعب'] : ['Easy', 'Medium', 'Hard'];
  String get aboutBody => _t('حبزبز — منبه يگعدك بستايل.\nالإصدار 1.0', 'Habzbz — an alarm with style.\nVersion 1.0');
  String get back => _t('رجوع', 'Back');

  // النغمات
  String get appSounds => _t('أصوات التطبيق', 'App sounds');
  String get phoneRingtones => _t('نغمات التلفون', 'Phone ringtones');
  String get fromDevice => _t('ملف أو أغنية من الجهاز', 'File or song from device');
  String get pickRingtone => _t('اختار نغمة من التلفون', 'Choose a phone ringtone');
  String get pickFile => _t('اختار ملف صوتي أو أغنية', 'Choose an audio file or song');
  String get chosen => _t('المختارة', 'Selected');
}
