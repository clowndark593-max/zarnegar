import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const ZarnegarApp());
}

// پالت رنگی شاد، گرم و سه‌بعدی (ست با آیکون سیمرغ زرنگار)
class ZarColors {
  static const Color tealDeep = Color(0xFF0A5463);
  static const Color tealMid = Color(0xFF127C8C);
  static const Color tealBright = Color(0xFF1FA6B5);
  static const Color sunGlow = Color(0xFFFFEFA8);
  static const Color goldBright = Color(0xFFFFDF5D);
  static const Color gold = Color(0xFFFFB703);
  static const Color goldDeep = Color(0xFFC97A00);
  static const Color outlineBrown = Color(0xFF3E2416);
  static const Color tileIvory = Color(0xFFFFFAF0);
  static const Color tileShadow = Color(0xFFD6BE96);
  static const Color bubbleCream = Color(0xFFFFF8E6);
  static const Color coral = Color(0xFFFF6B57);
  static const Color mint = Color(0xFF28E0A0);
  static const Color jewelBlue = Color(0xFF36D1DC);
}

class ZarnegarApp extends StatelessWidget {
  const ZarnegarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'زرنگار',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Vazirmatn',
        scaffoldBackgroundColor: ZarColors.tealDeep,
        colorScheme: const ColorScheme.dark(
          primary: ZarColors.gold,
          secondary: ZarColors.mint,
          surface: ZarColors.tealMid,
        ),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const ZarnegarRoot(),
    );
  }
}

// ============================================================
// موتور صوتی بازی (افکت‌های پلکانی + موزیک پس‌زمینه + ذخیره تنظیمات)
// ============================================================
class SoundManager extends ChangeNotifier {
  SoundManager._();
  static final SoundManager instance = SoundManager._();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final List<AudioPlayer> _sfxPool = List.generate(4, (_) => AudioPlayer());
  int _poolIdx = 0;

  bool sfxEnabled = true;
  bool musicEnabled = true;
  bool _initialized = false;
  bool _bgmStarted = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    final prefs = await SharedPreferences.getInstance();
    sfxEnabled = prefs.getBool('zar_sfx') ?? true;
    musicEnabled = prefs.getBool('zar_music') ?? true;

    try {
      final sfxContext = AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none,
        ),
      );
      for (final p in _sfxPool) {
        await p.setAudioContext(sfxContext);
        await p.setReleaseMode(ReleaseMode.stop);
      }
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.28);
    } catch (_) {}

    if (musicEnabled) {
      await _startBgm();
    }
    notifyListeners();
  }

  Future<void> _startBgm() async {
    try {
      if (!_bgmStarted) {
        await _bgmPlayer.play(AssetSource('sounds/bgm.wav'));
        _bgmStarted = true;
      } else {
        await _bgmPlayer.resume();
      }
    } catch (_) {}
  }

  Future<void> pauseBgm() async {
    try {
      if (_bgmStarted) await _bgmPlayer.pause();
    } catch (_) {}
  }

  Future<void> resumeBgm() async {
    if (!musicEnabled) return;
    await _startBgm();
  }

  Future<void> toggleSfx() async {
    sfxEnabled = !sfxEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('zar_sfx', sfxEnabled);
    if (sfxEnabled) playClick();
    notifyListeners();
  }

  Future<void> toggleMusic() async {
    musicEnabled = !musicEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('zar_music', musicEnabled);
    if (musicEnabled) {
      await _startBgm();
    } else {
      await pauseBgm();
    }
    notifyListeners();
  }

  Future<void> _playSfx(String fileName, {double volume = 0.85}) async {
    if (!sfxEnabled) return;
    try {
      final player = _sfxPool[_poolIdx];
      _poolIdx = (_poolIdx + 1) % _sfxPool.length;
      await player.stop();
      await player.setVolume(volume);
      await player.play(AssetSource('sounds/$fileName'));
    } catch (_) {}
  }

  void playNote(int step) => _playSfx('note_${step.clamp(0, 6)}.wav', volume: 0.78);
  void playClick() => _playSfx('click.wav', volume: 0.65);
  void playWordOk() => _playSfx('word_ok.wav', volume: 0.88);
  void playExtraWord() => _playSfx('extra_word.wav', volume: 0.85);
  void playWordBad() => _playSfx('word_bad.wav', volume: 0.72);
  void playCoin() => _playSfx('coin.wav', volume: 0.85);
  void playWin() => _playSfx('win.wav', volume: 0.92);
}

// ============================================================
// مدل و دیتای ۱۰۰ مرحله کامل دیوان زرنگار (۵ دفتر × ۲۰ مرحله)
// ============================================================
class ZarLevel {
  final int number;
  final String chapter;
  final List<String> letters;
  final List<String> words;
  final List<String> extraWords;

  const ZarLevel(
    this.number,
    this.chapter,
    this.letters,
    this.words,
    this.extraWords,
  );
}

const String _ch1 = 'دفتر اول: دیباچه';
const String _ch2 = 'دفتر دوم: گلستان';
const String _ch3 = 'دفتر سوم: گنجینه';
const String _ch4 = 'دفتر چهارم: شاهنامه';
const String _ch5 = 'دفتر پنجم: هفت‌خان سیمرغ';

const List<ZarLevel> kZarLevels = [
  // دفتر اول: دیباچه (۱ تا ۲۰)
  ZarLevel(1, _ch1, ['م', 'ا', 'ر'], ['مار', 'رام'], ['امر']),
  ZarLevel(2, _ch1, ['س', 'ب', 'ز'], ['سبز', 'بز', 'بس'], []),
  ZarLevel(3, _ch1, ['د', 'ر', 'س'], ['درس', 'سرد', 'در', 'سر'], ['سد']),
  ZarLevel(4, _ch1, ['ن', 'ا', 'م', 'ه'], ['نامه', 'نام', 'ماه', 'نم'], ['هم', 'من', 'امن']),
  ZarLevel(5, _ch1, ['ب', 'ا', 'ر', 'ا', 'ن'], ['باران', 'انار', 'بار', 'نار'], ['ران', 'ابر', 'ناب', 'رب']),
  ZarLevel(6, _ch1, ['د', 'س', 'ت', 'ر'], ['درست', 'دست', 'سرد', 'ترس'], ['درس', 'در', 'سر', 'تر', 'سد']),
  ZarLevel(7, _ch1, ['ش', 'ی', 'ر', 'ن'], ['شیر', 'ریش', 'نیش', 'نشر'], ['شن', 'شر']),
  ZarLevel(8, _ch1, ['گ', 'ل', 'ا', 'ب'], ['گلاب', 'بال', 'گل', 'لب'], ['بلا']),
  ZarLevel(9, _ch1, ['س', 'ت', 'ا', 'ر', 'ه'], ['ستاره', 'راست', 'تار', 'سار', 'ترس'], ['است', 'سر', 'تر', 'سه', 'تاس', 'سرا']),
  ZarLevel(10, _ch1, ['د', 'ر', 'ی', 'ا'], ['دریا', 'یاد', 'یار', 'دیر', 'دار'], ['رد', 'در', 'راد']),
  ZarLevel(11, _ch1, ['ک', 'ت', 'ا', 'ب'], ['کتاب', 'تاب', 'باک', 'کت', 'تک'], ['تاک', 'با']),
  ZarLevel(12, _ch1, ['ب', 'ه', 'ا', 'ر', 'ن'], ['بهار', 'نهر', 'بره', 'ناب', 'انبر'], ['بار', 'نار', 'ابر', 'راه', 'هنر', 'بهر', 'هر', 'به', 'ران']),
  ZarLevel(13, _ch1, ['ش', 'م', 'ش', 'ی', 'ر'], ['شمشیر', 'شیر', 'ریش', 'شمش', 'شرم'], ['مشیر', 'میش', 'شر']),
  ZarLevel(14, _ch1, ['پ', 'ر', 'و', 'ا', 'ز'], ['پرواز', 'راز', 'روز', 'پارو', 'زور'], ['پرز', 'پر', 'زر', 'او']),
  ZarLevel(15, _ch1, ['خ', 'و', 'ر', 'ش', 'ی', 'د'], ['خورشید', 'خورد', 'شیر', 'دور', 'شور', 'ریش'], ['خوش', 'دوش', 'خرد', 'خور', 'رود', 'دیر', 'در', 'رد', 'خود', 'شود', 'روش']),
  ZarLevel(16, _ch1, ['گ', 'ل', 'س', 'ت', 'ا', 'ن'], ['گلستان', 'سنگ', 'تنگ', 'سال', 'گل', 'لنگ'], ['تاس', 'سگ', 'است', 'گسل']),
  ZarLevel(17, _ch1, ['ش', 'ی', 'ر', 'ا', 'ز'], ['شیراز', 'شیر', 'راز', 'ریش', 'زیر'], ['زار', 'زر', 'شر']),
  ZarLevel(18, _ch1, ['ف', 'ی', 'ر', 'و', 'ز', 'ه'], ['فیروزه', 'فیروز', 'روز', 'زیر', 'زور', 'فرز'], ['روزه', 'زهر', 'رز', 'زر', 'هر']),
  ZarLevel(19, _ch1, ['م', 'ه', 'ت', 'ا', 'ب'], ['مهتاب', 'ماه', 'تاب', 'مات', 'بام'], ['بها', 'هم', 'ته', 'به']),
  ZarLevel(20, _ch1, ['د', 'ی', 'و', 'ا', 'ن'], ['دیوان', 'دیو', 'دین', 'یاد', 'نوا'], ['وان', 'دان', 'دون', 'نود', 'این']),

  // دفتر دوم: گلستان (۲۱ تا ۴۰)
  ZarLevel(21, _ch2, ['ز', 'ر', 'ن', 'گ', 'ا', 'ر'], ['زرنگار', 'زرنگ', 'نگار', 'رنگ', 'گران', 'زار'], ['راز', 'نار', 'ران', 'گاز', 'زر', 'رز', 'ارز', 'گرز', 'زنگ']),
  ZarLevel(22, _ch2, ['س', 'ی', 'م', 'ر', 'غ'], ['سیمرغ', 'سیم', 'سیر', 'مرغ', 'غم'], ['رسم', 'سم', 'سر', 'سرم', 'مس']),
  ZarLevel(23, _ch2, ['پ', 'ا', 'د', 'ش', 'ا', 'ه'], ['پادشاه', 'شاه', 'شاد', 'پاشا', 'پاد', 'پشه'], ['پاش', 'پا', 'ده', 'شهد']),
  ZarLevel(24, _ch2, ['ک', 'ا', 'ش', 'ا', 'ن', 'ه'], ['کاشانه', 'کاشان', 'شانه', 'کاش', 'شان', 'اشک'], ['کان', 'کاه', 'شاه', 'نه', 'که']),
  ZarLevel(25, _ch2, ['ش', 'ا', 'ه', 'ک', 'ا', 'ر'], ['شاهکار', 'شاه', 'کار', 'شکار', 'شکر', 'راه'], ['کاه', 'اشک', 'کاش', 'ره', 'شر', 'کش']),
  ZarLevel(26, _ch2, ['ن', 'ی', 'ل', 'و', 'ف', 'ر'], ['نیلوفر', 'نور', 'فیل', 'روی', 'نفر', 'فنی'], ['فن', 'فرو', 'فر']),
  ZarLevel(27, _ch2, ['ک', 'ه', 'ک', 'ش', 'ا', 'ن'], ['کهکشان', 'شانه', 'کاش', 'شاه', 'اشک', 'کاه'], ['شان', 'کان', 'کش', 'شن', 'که', 'نه', 'شکن', 'شک']),
  ZarLevel(28, _ch2, ['د', 'ر', 'خ', 'ش', 'ا', 'ن'], ['درخشان', 'درخش', 'شان', 'شاد', 'خرد', 'دار'], ['رخش', 'نار', 'ران', 'خان', 'دان', 'شاخ', 'در', 'رد', 'نخ']),
  ZarLevel(29, _ch2, ['ا', 'ص', 'ف', 'ه', 'ا', 'ن'], ['اصفهان', 'صفا', 'نصف', 'صنف', 'فنا', 'صف'], ['نه']),
  ZarLevel(30, _ch2, ['گ', 'ن', 'ج', 'ی', 'ن', 'ه'], ['گنجینه', 'گنج', 'جنگ', 'نگین', 'جین'], ['جن', 'نی', 'نه']),
  ZarLevel(31, _ch2, ['ن', 'ا', 'ر', 'ن', 'ج'], ['نارنج', 'نجار', 'نار', 'ران', 'جان', 'رنج'], ['نان', 'جن']),
  ZarLevel(32, _ch2, ['چ', 'ن', 'ا', 'ر'], ['چنار', 'چار', 'نار', 'ران'], ['چرا']),
  ZarLevel(33, _ch2, ['س', 'پ', 'ی', 'د', 'ه'], ['سپیده', 'سپید', 'سید', 'دیس', 'پس'], ['ده', 'سه']),
  ZarLevel(34, _ch2, ['ب', 'و', 'س', 'ت', 'ا', 'ن'], ['بوستان', 'بوس', 'توس', 'تاب', 'ناب', 'بان'], ['است', 'تاس', 'سوت', 'بوت', 'نو', 'بت']),
  ZarLevel(35, _ch2, ['پ', 'ر', 'و', 'ا', 'ن', 'ه'], ['پروانه', 'پارو', 'نوار', 'پاره', 'پناه', 'نهر'], ['پر', 'پهن', 'نوا', 'راه', 'هوا', 'وان', 'پروا']),
  ZarLevel(36, _ch2, ['ش', 'ک', 'و', 'ف', 'ه'], ['شکوفه', 'کوه', 'کفش', 'فک', 'شک', 'کف'], ['کش', 'شو', 'که']),
  ZarLevel(37, _ch2, ['ش', 'ب', 'ن', 'م'], ['شبنم', 'شب', 'نم', 'من', 'بم'], ['شن']),
  ZarLevel(38, _ch2, ['گ', 'ل', 'د', 'ا', 'ن'], ['گلدان', 'دال', 'دان', 'گل', 'لنگ', 'گدا'], ['دل', 'گند']),
  ZarLevel(39, _ch2, ['س', 'ا', 'ح', 'ل'], ['ساحل', 'حال', 'سال', 'حل'], ['حس']),
  ZarLevel(40, _ch2, ['ج', 'ن', 'گ', 'ل'], ['جنگل', 'جنگ', 'گنج', 'لنگ', 'گل'], ['جن']),

  // دفتر سوم: گنجینه (۴۱ تا ۶۰)
  ZarLevel(41, _ch3, ['ف', 'ر', 'ش', 'ت', 'ه'], ['فرشته', 'فرش', 'شتر', 'رشته', 'تشر', 'شرف'], ['شر', 'تر', 'هفت']),
  ZarLevel(42, _ch3, ['گ', 'و', 'ه', 'ر'], ['گوهر', 'گروه', 'گور', 'هر'], ['ره', 'رو']),
  ZarLevel(43, _ch3, ['ز', 'م', 'ر', 'د'], ['زمرد', 'مرد', 'مزد', 'درز', 'زرد'], ['در', 'رد', 'رز', 'زر', 'رم', 'دم']),
  ZarLevel(44, _ch3, ['م', 'ر', 'ج', 'ا', 'ن'], ['مرجان', 'جام', 'جان', 'مار', 'نار', 'ران'], ['رام', 'رنج', 'من']),
  ZarLevel(45, _ch3, ['ا', 'ل', 'م', 'ا', 'س'], ['الماس', 'سلام', 'سال', 'سام', 'مال', 'لام'], ['مس', 'لمس', 'سل', 'ما']),
  ZarLevel(46, _ch3, ['گ', 'ن', 'ج', 'و', 'ر'], ['گنجور', 'گنج', 'جنگ', 'جور', 'نور', 'گور'], ['رنج', 'رو', 'نو']),
  ZarLevel(47, _ch3, ['خ', 'ز', 'ا', 'ن', 'ه'], ['خزانه', 'خزان', 'خانه', 'خزه', 'ناز', 'زن'], ['خان', 'نه']),
  ZarLevel(48, _ch3, ['پ', 'ی', 'ر', 'و', 'ز'], ['پیروز', 'روز', 'زیر', 'زور', 'پیر', 'پری'], ['پر', 'زر', 'رز', 'روی']),
  ZarLevel(49, _ch3, ['د', 'ل', 'ب', 'ن', 'د'], ['دلبند', 'بلند', 'بند', 'بدن', 'دل', 'لب'], ['بد', 'بلد']),
  ZarLevel(50, _ch3, ['ه', 'م', 'ر', 'ا', 'ه'], ['همراه', 'ماه', 'راه', 'مهر', 'همه', 'مار'], ['رام', 'هم', 'هر', 'ره']),
  ZarLevel(51, _ch3, ['چ', 'ش', 'م', 'ا', 'ن'], ['چشمان', 'چشم', 'شام', 'ماش', 'شان', 'نام'], ['شن', 'من', 'شما']),
  ZarLevel(52, _ch3, ['پ', 'ن', 'ج', 'ر', 'ه'], ['پنجره', 'پنجه', 'پنج', 'رنج', 'پهن', 'نهر'], ['پر', 'هر', 'ره', 'پره']),
  ZarLevel(53, _ch3, ['ف', 'ا', 'ن', 'و', 'س'], ['فانوس', 'افسون', 'نوا', 'وان', 'فن'], ['نو', 'او', 'سنا']),
  ZarLevel(54, _ch3, ['س', 'م', 'ا', 'و', 'ر'], ['سماور', 'سوار', 'سرم', 'مار', 'رام', 'سار'], ['وام', 'سم', 'سر', 'مور', 'سور']),
  ZarLevel(55, _ch3, ['ق', 'ا', 'ل', 'ی', 'چ', 'ه'], ['قالیچه', 'قالی', 'چاله', 'چاق', 'لایه', 'چای'], ['قال', 'چال', 'قله', 'چاه']),
  ZarLevel(56, _ch3, ['گ', 'ل', 'ز', 'ا', 'ر'], ['گلزار', 'زار', 'راز', 'گاز', 'گل', 'لرز'], ['زر', 'رز', 'گرز', 'ارز']),
  ZarLevel(57, _ch3, ['س', 'پ', 'ه', 'ر', 'ی'], ['سپهری', 'سپهر', 'سپر', 'پسر', 'پیر', 'سیر'], ['پری', 'سر', 'پر', 'هر', 'ره']),
  ZarLevel(58, _ch3, ['ش', 'ه', 'ر', 'ی', 'ا', 'ر'], ['شهریار', 'شهر', 'شاه', 'شیر', 'ریش', 'یار'], ['راه', 'شر', 'هر', 'ره', 'شرار']),
  ZarLevel(59, _ch3, ['د', 'ی', 'د', 'ا', 'ر'], ['دیدار', 'دیر', 'دار', 'یاد', 'یار', 'دید'], ['در', 'رد', 'راد', 'داد']),
  ZarLevel(60, _ch3, ['س', 'ر', 'ا', 'ی', 'ش'], ['سرایش', 'سیر', 'شیر', 'ریش', 'سار', 'یار'], ['سرا', 'سر', 'شر', 'یاس']),

  // دفتر چهارم: شاهنامه (۶۱ تا ۸۰)
  ZarLevel(61, _ch4, ['ر', 'س', 'ت', 'م'], ['رستم', 'سرم', 'رسم', 'ترس', 'متر', 'مست'], ['سر', 'سم', 'تر', 'مس', 'رم']),
  ZarLevel(62, _ch4, ['س', 'ه', 'ر', 'ا', 'ب'], ['سهراب', 'بهار', 'سراب', 'بهر', 'سار', 'بار'], ['ابر', 'راه', 'بره', 'سر', 'هر', 'رب', 'به']),
  ZarLevel(63, _ch4, ['ک', 'ا', 'و', 'ه'], ['کاوه', 'کوه', 'کاه', 'هوا'], ['که', 'او']),
  ZarLevel(64, _ch4, ['ف', 'ر', 'د', 'و', 'س'], ['فردوس', 'سرود', 'دور', 'رود', 'سود', 'سرد'], ['درس', 'فرد', 'سفر', 'در', 'رد', 'سر']),
  ZarLevel(65, _ch4, ['پ', 'ه', 'ل', 'و', 'ا', 'ن'], ['پهلوان', 'پناه', 'نهال', 'ناله', 'پهن', 'وان'], ['نوا', 'هوا', 'پله', 'هل', 'نو', 'پلو']),
  ZarLevel(66, _ch4, ['س', 'پ', 'ا', 'ه', 'ی'], ['سپاهی', 'سپاه', 'سیاه', 'پایه', 'پاس', 'پیه'], ['پا', 'سه', 'یاس', 'هیس', 'سی']),
  ZarLevel(67, _ch4, ['ش', 'ه', 'ن', 'ا', 'م', 'ه'], ['شهنامه', 'نامه', 'شاه', 'ماه', 'نام', 'شام'], ['شانه', 'همه', 'هم', 'من', 'نه', 'مه', 'شان']),
  ZarLevel(68, _ch4, ['د', 'ل', 'ا', 'و', 'ر'], ['دلاور', 'دارو', 'وارد', 'دور', 'رود', 'دار'], ['دال', 'دل', 'در', 'رد', 'راد']),
  ZarLevel(69, _ch4, ['س', 'ر', 'ب', 'ا', 'ز'], ['سرباز', 'باز', 'سار', 'بار', 'راز', 'زار'], ['سبز', 'سرب', 'ابر', 'بز', 'بس', 'سر', 'زر', 'رز', 'ارز']),
  ZarLevel(70, _ch4, ['ت', 'ا', 'ج', 'د', 'ا', 'ر'], ['تاجدار', 'تاجر', 'تاج', 'تار', 'دار', 'دراج'], ['راد', 'در', 'رد', 'تر', 'جا', 'جد']),
  ZarLevel(71, _ch4, ['ف', 'ر', 'م', 'ا', 'ن'], ['فرمان', 'نرم', 'مار', 'رام', 'نام', 'نار'], ['ران', 'فر', 'من', 'فن', 'امر', 'فرم']),
  ZarLevel(72, _ch4, ['ش', 'ک', 'و', 'ه'], ['شکوه', 'کوه', 'شوک', 'کشو'], ['کش', 'شک', 'که']),
  ZarLevel(73, _ch4, ['پ', 'ی', 'ک', 'ا', 'ر'], ['پیکار', 'پارک', 'پیر', 'پاک', 'کار', 'یار'], ['پری', 'پر', 'پیک', 'کی']),
  ZarLevel(74, _ch4, ['ب', 'ا', 'ر', 'گ', 'ا', 'ه'], ['بارگاه', 'بهار', 'گاه', 'بار', 'راه', 'برگ'], ['ابر', 'بره', 'بهر', 'گربه', 'هر', 'به']),
  ZarLevel(75, _ch4, ['ر', 'خ', 'ش', 'ا', 'ن'], ['رخشان', 'رخش', 'شان', 'شاخ', 'خان', 'نار'], ['ران', 'شر', 'شن', 'نخ']),
  ZarLevel(76, _ch4, ['س', 'ر', 'و', 'ر', 'ی'], ['سروری', 'سرور', 'سوری', 'سرو', 'سیر', 'روی'], ['سر', 'رو', 'سی']),
  ZarLevel(77, _ch4, ['ش', 'م', 'ش', 'ا', 'د'], ['شمشاد', 'شاد', 'شام', 'دام', 'شمش', 'ماش'], ['دم', 'شد', 'مد']),
  ZarLevel(78, _ch4, ['س', 'پ', 'ی', 'د', 'ا', 'ر'], ['سپیدار', 'سپید', 'دریا', 'پدر', 'پسر', 'سپر'], ['دیر', 'سیر', 'پیر', 'دار', 'یار', 'سار', 'پری', 'سرد', 'درس']),
  ZarLevel(79, _ch4, ['ک', 'م', 'ا', 'ن', 'گ', 'ر'], ['کمانگر', 'کمان', 'مکان', 'گران', 'رنگ', 'گام'], ['کار', 'مار', 'نار', 'ران', 'رام', 'نام', 'گرم', 'مرگ', 'کم', 'نرم']),
  ZarLevel(80, _ch4, ['ج', 'ا', 'و', 'ی', 'د'], ['جاوید', 'جادو', 'دیو', 'یاد', 'جو', 'جا'], ['دی']),

  // دفتر پنجم: هفت‌خان سیمرغ (۸۱ تا ۱۰۰)
  ZarLevel(81, _ch5, ['پ', 'ر', 'س', 'ت', 'و'], ['پرستو', 'پوست', 'سرو', 'پست', 'تور', 'سوت'], ['پر', 'سر', 'تر', 'توس', 'پسر', 'سپر', 'ترس']),
  ZarLevel(82, _ch5, ['ک', 'ب', 'و', 'ت', 'ر'], ['کبوتر', 'کوتر', 'بکر', 'تور', 'تبر', 'بوت'], ['کر', 'تر', 'بت', 'کت', 'تک']),
  ZarLevel(83, _ch5, ['م', 'ر', 'غ', 'ز', 'ا', 'ر'], ['مرغزار', 'مرغ', 'مغز', 'غار', 'زار', 'راز'], ['مار', 'رام', 'غم', 'زر', 'رز', 'ارز']),
  ZarLevel(84, _ch5, ['ک', 'و', 'ه', 'س', 'ا', 'ر'], ['کوهسار', 'کوه', 'سوار', 'سوره', 'سار', 'کار'], ['راه', 'کاه', 'سرو', 'کور', 'کره', 'سر', 'هر', 'ره']),
  ZarLevel(85, _ch5, ['ب', 'ا', 'م', 'د', 'ا', 'د'], ['بامداد', 'بام', 'دام', 'باد', 'داد', 'دما'], ['بم', 'دم', 'بد', 'مد']),
  ZarLevel(86, _ch5, ['ش', 'ب', 'چ', 'ر', 'ا', 'غ'], ['شبچراغ', 'چراغ', 'چرا', 'غار', 'باغ', 'چرب'], ['بار', 'شب', 'ابر', 'شر', 'رب']),
  ZarLevel(87, _ch5, ['د', 'م', 'ا', 'و', 'ن', 'د'], ['دماوند', 'دام', 'دون', 'نود', 'وان', 'نوا'], ['نام', 'دم', 'من', 'نو', 'داد', 'مد']),
  ZarLevel(88, _ch5, ['ا', 'ل', 'ب', 'ر', 'ز'], ['البرز', 'لرز', 'باز', 'راز', 'زار', 'بال'], ['بز', 'لب', 'زر', 'رز', 'ابر', 'بار', 'ارز', 'بلا']),
  ZarLevel(89, _ch5, ['ک', 'ر', 'م', 'ا', 'ن'], ['کرمان', 'مکان', 'کرم', 'کمر', 'کار', 'مار'], ['نار', 'نام', 'رام', 'ران', 'کم', 'من', 'نرم']),
  ZarLevel(90, _ch5, ['ت', 'ب', 'ر', 'ی', 'ز'], ['تبریز', 'بریز', 'تیز', 'زیر', 'تبر', 'تیر'], ['ریز', 'بز', 'زر', 'رز', 'تر']),
  ZarLevel(91, _ch5, ['گ', 'ی', 'ل', 'ا', 'ن'], ['گیلان', 'نیل', 'لنگ', 'گل', 'این', 'نی'], ['یل', 'گالن']),
  ZarLevel(92, _ch5, ['ه', 'م', 'د', 'ا', 'ن'], ['همدان', 'نامه', 'دانه', 'ماه', 'دام', 'دهن'], ['نام', 'هم', 'من', 'دم', 'ده', 'نه']),
  ZarLevel(93, _ch5, ['ز', 'ن', 'ج', 'ا', 'ن'], ['زنجان', 'جان', 'نان', 'ناز', 'زن', 'جن'], []),
  ZarLevel(94, _ch5, ['ک', 'ا', 'ش', 'م', 'ر'], ['کاشمر', 'شکار', 'شکر', 'شرم', 'کمر', 'شام'], ['کار', 'مار', 'رام', 'کرم', 'کاش', 'اشک', 'ماش', 'کم', 'شر']),
  ZarLevel(95, _ch5, ['ب', 'و', 'ش', 'ه', 'ر'], ['بوشهر', 'شوهر', 'شهر', 'شوره', 'شور', 'بره'], ['بهر', 'شبه', 'شر', 'هر', 'ره', 'به', 'رب']),
  ZarLevel(96, _ch5, ['م', 'ه', 'ر', 'ب', 'ا', 'ن'], ['مهربان', 'بهار', 'نامه', 'انبر', 'مهر', 'ماه'], ['بار', 'نار', 'مار', 'رام', 'ران', 'نام', 'بره', 'بهر', 'ناب', 'نهر', 'راه', 'هنر', 'هم', 'من']),
  ZarLevel(97, _ch5, ['پ', 'ا', 'ی', 'ن', 'د', 'ه'], ['پاینده', 'پناه', 'دانه', 'پایه', 'پهن', 'پند'], ['پا', 'ده', 'نه', 'پی', 'دان', 'یاد', 'دین']),
  ZarLevel(98, _ch5, ['ن', 'و', 'ر', 'و', 'ز', 'ی'], ['نوروزی', 'نوروز', 'نور', 'روز', 'زور', 'وزن'], ['زیر', 'روی', 'زر', 'رز', 'نو', 'نی']),
  ZarLevel(99, _ch5, ['ا', 'ی', 'ر', 'ا', 'ن', 'ی'], ['ایرانی', 'ایران', 'یاران', 'انار', 'یار', 'نار'], ['ران', 'این', 'نی']),
  ZarLevel(100, _ch5, ['ج', 'ا', 'و', 'د', 'ا', 'ن'], ['جاودان', 'جادو', 'جوان', 'وان', 'نوا', 'جان'], ['دان', 'دون', 'نود', 'جو', 'جا', 'نو']),
];

// ============================================================
// بسته‌های بازارچه اشرفی (آماده اتصال به پولاکی بازار و مایکت)
// ============================================================
class StorePack {
  final String sku;
  final String title;
  final String subtitle;
  final int ashrafi;
  final String priceToman;
  final String? badge;
  final bool removesAds;
  final bool isStarter;

  const StorePack({
    required this.sku,
    required this.title,
    required this.subtitle,
    required this.ashrafi,
    required this.priceToman,
    this.badge,
    this.removesAds = false,
    this.isStarter = false,
  });
}

const List<StorePack> kStorePacks = [
  StorePack(
    sku: 'zarnegar_starter',
    title: 'پیشنهاد خوش‌آمدگویی',
    subtitle: 'فقط یک‌بار خرید با ۷۵٪ تخفیف ویژه شروع',
    ashrafi: 400,
    priceToman: '۱۹,۰۰۰ تومان',
    badge: 'ویژه شروع',
    isStarter: true,
  ),
  StorePack(
    sku: 'zarnegar_eco',
    title: 'بسته اقتصادی',
    subtitle: 'دم‌دستی برای عبور سریع از مراحل سخت',
    ashrafi: 350,
    priceToman: '۲۹,۰۰۰ تومان',
  ),
  StorePack(
    sku: 'zarnegar_silver',
    title: 'بسته نقره‌ای',
    subtitle: '۲۰٪ به‌صرفه‌تر از بسته اقتصادی',
    ashrafi: 850,
    priceToman: '۵۹,۰۰۰ تومان',
  ),
  StorePack(
    sku: 'zarnegar_gold',
    title: 'بسته ویژه (طلایی)',
    subtitle: 'انتخاب اول بازیکنان حرفه‌ای زرنگار',
    ashrafi: 2000,
    priceToman: '۱۱۹,۰۰۰ تومان',
    badge: 'پرفروش‌ترین',
  ),
  StorePack(
    sku: 'zarnegar_royal',
    title: 'خزانه شاهانه',
    subtitle: 'آماده برای لیگ‌ها و چالش‌های آینده',
    ashrafi: 4800,
    priceToman: '۲۴۹,۰۰۰ تومان',
  ),
  StorePack(
    sku: 'zarnegar_legend',
    title: 'گنج افسانه‌ای',
    subtitle: '۱۲,۰۰۰ اشرفی + حذف همیشگی تبلیغات',
    ashrafi: 12000,
    priceToman: '۴۹۹,۰۰۰ تومان',
    badge: 'افسانه‌ای',
    removesAds: true,
  ),
  StorePack(
    sku: 'zarnegar_remove_ads',
    title: 'حذف همیشگی تبلیغات',
    subtitle: 'بازی بدون وقفه و حذف تبلیغات بین‌مرحله‌ای',
    ashrafi: 0,
    priceToman: '۶۹,۰۰۰ تومان',
    removesAds: true,
  ),
];

const List<int> kDailyRewards = [15, 25, 35, 50, 65, 80, 100];

// ============================================================
// مدیریت وضعیت، ذخیره دائمی و اقتصاد اشرفی
// ============================================================
class GameProgress extends ChangeNotifier {
  static const int minHintCost = 40;
  static const int costBulb = 40;
  static const int costMagnifier = 70;
  static const int costBomb = 100;
  static const int costGoldenKey = 150;
  static const int rewardVideoAshrafi = 30;
  static const int extraWordsTarget = 5;
  static const int extraWordsReward = 25;

  int ashrafi = 120;
  int unlockedStage = 1;
  int extraWordsProgress = 0;
  bool adsRemoved = false;
  bool starterPurchased = false;
  bool tutorialDone = false;
  int dailyStreak = 0;
  String lastDailyClaimDate = '';
  int stagesCompletedSinceAd = 0;
  bool loaded = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    ashrafi = prefs.getInt('zar_ashrafi') ?? 120;
    unlockedStage = prefs.getInt('zar_stage') ?? 1;
    extraWordsProgress = prefs.getInt('zar_extra') ?? 0;
    adsRemoved = prefs.getBool('zar_no_ads') ?? false;
    starterPurchased = prefs.getBool('zar_starter') ?? false;
    tutorialDone = prefs.getBool('zar_tutorial_done') ?? false;
    dailyStreak = prefs.getInt('zar_daily_streak') ?? 0;
    lastDailyClaimDate = prefs.getString('zar_daily_date') ?? '';
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('zar_ashrafi', ashrafi);
    await prefs.setInt('zar_stage', unlockedStage);
    await prefs.setInt('zar_extra', extraWordsProgress);
    await prefs.setBool('zar_no_ads', adsRemoved);
    await prefs.setBool('zar_starter', starterPurchased);
    await prefs.setBool('zar_tutorial_done', tutorialDone);
    await prefs.setInt('zar_daily_streak', dailyStreak);
    await prefs.setString('zar_daily_date', lastDailyClaimDate);
  }

  Future<void> markTutorialDone() async {
    if (tutorialDone) return;
    tutorialDone = true;
    await _save();
    notifyListeners();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  bool get canClaimDaily => lastDailyClaimDate != _todayKey();

  Future<int> claimDailyReward() async {
    if (!canClaimDaily) return 0;
    final reward = kDailyRewards[dailyStreak % kDailyRewards.length];
    ashrafi += reward;
    dailyStreak = (dailyStreak + 1) % kDailyRewards.length;
    lastDailyClaimDate = _todayKey();
    await _save();
    SoundManager.instance.playCoin();
    notifyListeners();
    return reward;
  }

  Future<void> addAshrafi(int amount) async {
    ashrafi += amount;
    await _save();
    SoundManager.instance.playCoin();
    notifyListeners();
  }

  Future<bool> spendAshrafi(int cost) async {
    if (ashrafi < cost) return false;
    ashrafi -= cost;
    await _save();
    notifyListeners();
    return true;
  }

  Future<bool> recordExtraWord() async {
    extraWordsProgress++;
    bool rewarded = false;
    if (extraWordsProgress >= extraWordsTarget) {
      extraWordsProgress = 0;
      ashrafi += extraWordsReward;
      rewarded = true;
    }
    await _save();
    notifyListeners();
    return rewarded;
  }

  Future<int> completeStage(int stageNumber) async {
    final isNewStage = stageNumber >= unlockedStage;
    final reward = isNewStage ? (stageNumber <= 50 ? 15 : 20) : 5;
    ashrafi += reward;
    stagesCompletedSinceAd++;
    if (isNewStage && stageNumber < kZarLevels.length) {
      unlockedStage = stageNumber + 1;
    }
    await _save();
    notifyListeners();
    return reward;
  }

  bool shouldShowInterstitial() {
    if (adsRemoved) return false;
    if (stagesCompletedSinceAd >= 3) {
      stagesCompletedSinceAd = 0;
      return true;
    }
    return false;
  }

  Future<void> applyPurchase(StorePack pack) async {
    // TODO: پس از دریافت کلید RSA از پیشخوان بازار، این بخش به flutter_poolakey وصل می‌شود
    ashrafi += pack.ashrafi;
    if (pack.removesAds) adsRemoved = true;
    if (pack.isStarter) starterPurchased = true;
    await _save();
    SoundManager.instance.playCoin();
    notifyListeners();
  }
}

String toPersianDigits(Object input) {
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  var out = input.toString();
  for (int i = 0; i < 10; i++) {
    out = out.replaceAll(en[i], fa[i]);
  }
  return out;
}

// ============================================================
// صفحه ریشه (با مدیریت خودکار قطع/وصل موزیک هنگام خروج از بازی)
// ============================================================
class ZarnegarRoot extends StatefulWidget {
  const ZarnegarRoot({super.key});

  @override
  State<ZarnegarRoot> createState() => _ZarnegarRootState();
}

class _ZarnegarRootState extends State<ZarnegarRoot>
    with WidgetsBindingObserver {
  final GameProgress _progress = GameProgress();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initAll();
  }

  Future<void> _initAll() async {
    await _progress.load();
    await SoundManager.instance.init();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      SoundManager.instance.pauseBgm();
    } else if (state == AppLifecycleState.resumed) {
      SoundManager.instance.resumeBgm();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        if (!_progress.loaded) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: ZarColors.goldBright),
            ),
          );
        }
        return HomeScreen(progress: _progress);
      },
    );
  }
}

// ============================================================
// صفحه اصلی با سیمرغ راهنما و دکمه‌های کنترل صدا و موزیک
// ============================================================
class HomeScreen extends StatelessWidget {
  final GameProgress progress;

  const HomeScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final currentLevel =
        kZarLevels[(progress.unlockedStage - 1).clamp(0, kZarLevels.length - 1)];
    final isFirstTime = !progress.tutorialDone;

    return Scaffold(
      body: SunburstBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Column(
              children: [
                // نوار بالا: اشرفی + صدا/موزیک + جایزه + بازارچه
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AshrafiBadge(
                      amount: progress.ashrafi,
                      onTap: () => _openStore(context),
                    ),
                    Row(
                      children: [
                        const SoundControlButtons(),
                        const SizedBox(width: 6),
                        _TopPillButton(
                          icon: Icons.card_giftcard_rounded,
                          label: 'جایزه',
                          highlight: progress.canClaimDaily,
                          onTap: () {
                            SoundManager.instance.playClick();
                            _showDailyRewardDialog(context);
                          },
                        ),
                        const SizedBox(width: 6),
                        _TopPillButton(
                          icon: Icons.storefront_rounded,
                          label: 'بازارچه',
                          onTap: () {
                            SoundManager.instance.playClick();
                            _openStore(context);
                          },
                        ),
                      ],
                    ),
                  ],
                ),

                const Spacer(),

                // سیمرغ کوچولو + لوگوی سه‌بعدی زرنگار
                const SimorghMascot(size: 108, mood: SimorghMood.cheering),
                const SizedBox(height: 2),
                const _Zarnegar3DLogo(),
                const SizedBox(height: 10),

                // حباب پیام سیمرغ
                SimorghSpeechBubble(
                  showAvatar: false,
                  message: isFirstTime
                      ? 'سلام قهرمان! من سیمرغ راهنمای توأم! بزن روی دکمه پایین تا بازی اول رو با هم تمرینی بریم!'
                      : 'خوش برگشتی رفیق! آماده‌ای مرحله ${toPersianDigits(progress.unlockedStage)} رو بترکونی و اشرفی جمع کنی؟',
                ),
                const SizedBox(height: 14),

                // کارت پیشرفت دفتر
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: ZarColors.tealDeep.withOpacity(0.84),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: ZarColors.goldBright, width: 1.8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.22),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            currentLevel.chapter,
                            style: const TextStyle(
                              color: ZarColors.goldBright,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'مرحله ${toPersianDigits(progress.unlockedStage)} از ${toPersianDigits(kZarLevels.length)}',
                            style: const TextStyle(
                              color: ZarColors.tileIvory,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress.unlockedStage / kZarLevels.length,
                          minHeight: 10,
                          backgroundColor: Colors.black26,
                          valueColor: const AlwaysStoppedAnimation<Color>(ZarColors.gold),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // دکمه اصلی سه‌بعدی شروع بازی
                JuicyButton(
                  label: isFirstTime
                      ? 'شروع بازی تمرینی با سیمرغ'
                      : 'شروع مرحله ${toPersianDigits(progress.unlockedStage)}',
                  icon: Icons.play_arrow_rounded,
                  onTap: () {
                    SoundManager.instance.playClick();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          progress: progress,
                          initialStageNumber: isFirstTime ? 1 : progress.unlockedStage,
                          startTutorial: isFirstTime,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),

                // دکمه‌های فرعی: دفترها، آموزش سیمرغ، ویدیوی رایگان
                Row(
                  children: [
                    Expanded(
                      child: _SecondaryActionTile(
                        icon: Icons.menu_book_rounded,
                        label: 'فهرست مراحل',
                        color: ZarColors.goldBright,
                        onTap: () {
                          SoundManager.instance.playClick();
                          _showLevelsSheet(context);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SecondaryActionTile(
                        icon: Icons.school_rounded,
                        label: 'تمرین با سیمرغ',
                        color: ZarColors.coral,
                        onTap: () {
                          SoundManager.instance.playClick();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => GameScreen(
                                progress: progress,
                                initialStageNumber: 1,
                                startTutorial: true,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SecondaryActionTile(
                        icon: Icons.play_circle_fill_rounded,
                        label: '+۳۰ اشرفی',
                        color: ZarColors.mint,
                        onTap: () {
                          SoundManager.instance.playClick();
                          showRewardedVideoDialog(context, progress);
                        },
                      ),
                    ),
                  ],
                ),

                const Spacer(),
                Text(
                  'زرنگار نسخه ۱.۲ • ۱۰۰ مرحله با صدا و فونت فارسی',
                  style: TextStyle(
                    color: ZarColors.tileIvory.withOpacity(0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openStore(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => StoreScreen(progress: progress)),
    );
  }

  void _showDailyRewardDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: ZarColors.bubbleCream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: ZarColors.gold, width: 3),
          ),
          title: const Row(
            children: [
              Icon(Icons.card_giftcard_rounded, color: ZarColors.goldDeep),
              SizedBox(width: 8),
              Text(
                'جایزه روزانه سیمرغ',
                style: TextStyle(
                  color: ZarColors.outlineBrown,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          content: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(kDailyRewards.length, (index) {
              final isCurrent = index == progress.dailyStreak;
              final isPast = index < progress.dailyStreak;
              return Container(
                width: 74,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? ZarColors.goldBright
                      : isPast
                          ? ZarColors.mint.withOpacity(0.25)
                          : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isCurrent
                        ? ZarColors.outlineBrown
                        : isPast
                            ? ZarColors.tealMid
                            : ZarColors.tileShadow,
                    width: isCurrent ? 2.2 : 1.2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'روز ${toPersianDigits(index + 1)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: ZarColors.outlineBrown,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '+${toPersianDigits(kDailyRewards[index])}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: ZarColors.goldDeep,
                      ),
                    ),
                    const Text(
                      'اشرفی',
                      style: TextStyle(fontSize: 10, color: ZarColors.outlineBrown),
                    ),
                  ],
                ),
              );
            }),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'بستن',
                style: TextStyle(color: ZarColors.outlineBrown, fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: progress.canClaimDaily ? ZarColors.gold : Colors.grey.shade400,
                foregroundColor: ZarColors.outlineBrown,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: progress.canClaimDaily
                  ? () async {
                      final earned = await progress.claimDailyReward();
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted && earned > 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: ZarColors.tealDeep,
                            content: Text(
                              'آفرین! ${toPersianDigits(earned)} اشرفی جایزه امروز به خزانه اضافه شد!',
                              style: const TextStyle(
                                color: ZarColors.goldBright,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }
                    }
                  : null,
              child: Text(
                progress.canClaimDaily ? 'دریافت جایزه' : 'امروز گرفتی',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showLevelsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ZarColors.bubbleCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'فهرست ۱۰۰ مرحله دیوان زرنگار',
                style: TextStyle(
                  color: ZarColors.outlineBrown,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: kZarLevels.length,
                  itemBuilder: (_, index) {
                    final stageNum = index + 1;
                    final unlocked = stageNum <= progress.unlockedStage;
                    final isCurrent = stageNum == progress.unlockedStage;
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: unlocked
                          ? () {
                              SoundManager.instance.playClick();
                              Navigator.pop(ctx);
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => GameScreen(
                                    progress: progress,
                                    initialStageNumber: stageNum,
                                    startTutorial: stageNum == 1 && !progress.tutorialDone,
                                  ),
                                ),
                              );
                            }
                          : null,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? ZarColors.gold
                              : unlocked
                                  ? ZarColors.tealBright
                                  : Colors.black12,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCurrent
                                ? ZarColors.outlineBrown
                                : unlocked
                                    ? ZarColors.tealDeep
                                    : Colors.black26,
                            width: isCurrent ? 2.2 : 1.4,
                          ),
                        ),
                        child: Center(
                          child: unlocked
                              ? Text(
                                  toPersianDigits(stageNum),
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                    color: isCurrent ? ZarColors.outlineBrown : Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.lock_rounded,
                                  size: 18,
                                  color: Colors.black38,
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// مراحل آموزش تعاملی سیمرغ در مرحله اول
// ============================================================
enum _TutorialStep {
  none,
  intro,
  swipeFirstWord,
  explainHints,
  swipeSecondWord,
}

// ============================================================
// صفحه اصلی بازی با چرخ حروف، صدا، سیمرغ راهنما و ۴ راهنما
// ============================================================
class GameScreen extends StatefulWidget {
  final GameProgress progress;
  final int initialStageNumber;
  final bool startTutorial;

  const GameScreen({
    super.key,
    required this.progress,
    required this.initialStageNumber,
    this.startTutorial = false,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late int _stageNumber;
  late ZarLevel _level;
  late List<String> _wheelLetters;
  final Map<int, Set<int>> _revealedCells = {};
  final Set<String> _foundExtraWords = {};

  List<int> _selectedIndices = [];
  Offset? _dragPosition;
  bool _magnifierMode = false;
  bool _stageCompleted = false;

  _TutorialStep _tutorialStep = _TutorialStep.none;
  late AnimationController _guideAnimController;

  String _simorghMessage = '';
  SimorghMood _simorghMood = SimorghMood.happy;
  Timer? _messageResetTimer;

  @override
  void initState() {
    super.initState();
    _guideAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _loadStage(widget.initialStageNumber, withTutorial: widget.startTutorial);
  }

  @override
  void dispose() {
    _messageResetTimer?.cancel();
    _guideAnimController.dispose();
    super.dispose();
  }

  void _loadStage(int stageNum, {bool withTutorial = false}) {
    _messageResetTimer?.cancel();
    _stageNumber = stageNum.clamp(1, kZarLevels.length);
    _level = kZarLevels[_stageNumber - 1];
    _wheelLetters = List<String>.from(_level.letters);
    _revealedCells.clear();
    for (int i = 0; i < _level.words.length; i++) {
      _revealedCells[i] = <int>{};
    }
    _foundExtraWords.clear();
    _selectedIndices = [];
    _dragPosition = null;
    _magnifierMode = false;
    _stageCompleted = false;

    if (withTutorial && _stageNumber == 1) {
      _tutorialStep = _TutorialStep.intro;
      _simorghMood = SimorghMood.cheering;
      _simorghMessage =
          'سلام قهرمان! من سیمرغ کوچولوی زرنگارم! بیا مرحله اول رو با هم تمرینی بریم تا قلق بازی دستت بیاد.';
    } else {
      _tutorialStep = _TutorialStep.none;
      _simorghMood = SimorghMood.happy;
      _simorghMessage =
          'انگشتت رو روی حروف بکش و واژه‌های مرحله ${toPersianDigits(_stageNumber)} رو پیدا کن!';
    }
  }

  void _setSimorghStatus(String msg, SimorghMood mood, {bool persist = false}) {
    _messageResetTimer?.cancel();
    setState(() {
      _simorghMessage = msg;
      _simorghMood = mood;
    });
    if (!persist && _tutorialStep == _TutorialStep.none) {
      _messageResetTimer = Timer(const Duration(seconds: 3), () {
        if (!mounted || _tutorialStep != _TutorialStep.none) return;
        setState(() {
          if (widget.progress.ashrafi < GameProgress.minHintCost) {
            _simorghMood = SimorghMood.guiding;
            _simorghMessage =
                'اشرفیت زیر ۴۰ تا شده! مرحله برو یا ویدیو ببین تا دوباره اشرفی جمع کنی.';
          } else {
            _simorghMood = SimorghMood.happy;
            _simorghMessage = 'خوب پیش میری! حروف رو به هم وصل کن و کلمه‌ها رو بساز.';
          }
        });
      });
    }
  }

  bool _isWordSolved(int wordIdx) {
    return (_revealedCells[wordIdx]?.length ?? 0) >= _level.words[wordIdx].length;
  }

  bool _allWordsSolved() {
    for (int i = 0; i < _level.words.length; i++) {
      if (!_isWordSolved(i)) return false;
    }
    return true;
  }

  String? _nextUnsolvedWord() {
    for (int i = 0; i < _level.words.length; i++) {
      if (!_isWordSolved(i)) return _level.words[i];
    }
    return null;
  }

  List<int> _tutorialIndicesForWord(String word) {
    final used = <int>{};
    final result = <int>[];
    for (int c = 0; c < word.length; c++) {
      final ch = word[c];
      for (int i = 0; i < _wheelLetters.length; i++) {
        if (!used.contains(i) && _wheelLetters[i] == ch) {
          used.add(i);
          result.add(i);
          break;
        }
      }
    }
    return result;
  }

  List<int> get _activeTutorialIndices {
    if (_tutorialStep != _TutorialStep.swipeFirstWord &&
        _tutorialStep != _TutorialStep.swipeSecondWord) {
      return const [];
    }
    final nextWord = _nextUnsolvedWord();
    if (nextWord == null) return const [];
    return _tutorialIndicesForWord(nextWord);
  }

  String _formatWordSteps(String word) {
    return word.split('').map((c) => '«$c»').join(' ← ');
  }

  void _advanceTutorialFromIntro() {
    SoundManager.instance.playClick();
    final firstWord = _nextUnsolvedWord() ?? _level.words.first;
    setState(() {
      _tutorialStep = _TutorialStep.swipeFirstWord;
      _simorghMood = SimorghMood.guiding;
      _simorghMessage =
          'انگشتت رو روی حروف بذار و به ترتیب ${_formatWordSteps(firstWord)} بکش تا «$firstWord» ساخته بشه!';
    });
  }

  void _advanceTutorialFromHints() {
    SoundManager.instance.playClick();
    final secondWord = _nextUnsolvedWord();
    if (secondWord == null) {
      setState(() => _tutorialStep = _TutorialStep.none);
      return;
    }
    setState(() {
      _tutorialStep = _TutorialStep.swipeSecondWord;
      _simorghMood = SimorghMood.guiding;
      _simorghMessage =
          'حالا نوبت کلمه دومه! طبق نور طلایی ${_formatWordSteps(secondWord)} رو بکش تا تمرین کامل بشه!';
    });
  }

  void _shuffleWheel() {
    HapticFeedback.selectionClick();
    SoundManager.instance.playClick();
    setState(() {
      _wheelLetters.shuffle(Random());
    });
    if (_tutorialStep == _TutorialStep.none) {
      _setSimorghStatus('جای حروف عوض شد؛ شاید اینجوری کلمه جدید به چشمت بخوره!', SimorghMood.happy);
    }
  }

  String get _currentFormedWord =>
      _selectedIndices.map((i) => _wheelLetters[i]).join();

  List<Offset> _letterOffsets(int count, double size) {
    final center = Offset(size / 2, size / 2);
    final radius = size * 0.34;
    return List.generate(count, (i) {
      final angle = -pi / 2 + (2 * pi * i / count);
      return Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
    });
  }

  void _handleWheelTouch(Offset localPos, double wheelSize) {
    if (_stageCompleted) return;
    if (_tutorialStep == _TutorialStep.intro ||
        _tutorialStep == _TutorialStep.explainHints) {
      return;
    }

    final offsets = _letterOffsets(_wheelLetters.length, wheelSize);
    final hitRadius = wheelSize * 0.14;

    setState(() {
      _dragPosition = localPos;
      for (int i = 0; i < offsets.length; i++) {
        if ((offsets[i] - localPos).distance <= hitRadius) {
          if (_selectedIndices.isEmpty) {
            _selectedIndices.add(i);
            HapticFeedback.selectionClick();
            SoundManager.instance.playNote(0);
          } else if (_selectedIndices.length >= 2 &&
              _selectedIndices[_selectedIndices.length - 2] == i) {
            _selectedIndices.removeLast();
            HapticFeedback.selectionClick();
            SoundManager.instance.playNote(_selectedIndices.length - 1);
          } else if (!_selectedIndices.contains(i)) {
            _selectedIndices.add(i);
            HapticFeedback.selectionClick();
            SoundManager.instance.playNote(_selectedIndices.length - 1);
          }
          break;
        }
      }
    });
  }

  Future<void> _handleWheelRelease() async {
    if (_selectedIndices.isEmpty) {
      setState(() => _dragPosition = null);
      return;
    }
    final word = _currentFormedWord;
    setState(() {
      _selectedIndices = [];
      _dragPosition = null;
    });

    if (word.length < 2) return;

    final matchIndex = _level.words.indexOf(word);
    if (matchIndex != -1) {
      if (_isWordSolved(matchIndex)) {
        SoundManager.instance.playClick();
        _setSimorghStatus('واژه «$word» رو قبلاً پیدا کردی رفیق!', SimorghMood.guiding);
        return;
      }
      HapticFeedback.mediumImpact();
      SoundManager.instance.playWordOk();
      setState(() {
        for (int c = 0; c < _level.words[matchIndex].length; c++) {
          _revealedCells[matchIndex]!.add(c);
        }
      });

      if (_allWordsSolved()) {
        await _onStageComplete();
        return;
      }

      if (_tutorialStep == _TutorialStep.swipeFirstWord) {
        setState(() {
          _tutorialStep = _TutorialStep.explainHints;
          _simorghMood = SimorghMood.cheering;
          _simorghMessage =
              'آفرین! «$word» رو عالی ساختی! 🎉 هر وقت تو مراحل سخت گیر کردی، از راهنماهای پایین استفاده کن (یا دکمه وسط چرخ رو بزن حروف جابه‌جا شن). یادت باشه اشرفیت زیر ۴۰ بیاد راهنما قفل میشه!';
        });
      } else {
        _setSimorghStatus('ایول! واژه «$word» کشف شد! 🎉', SimorghMood.cheering);
      }
      return;
    }

    if (_level.extraWords.contains(word)) {
      if (_foundExtraWords.contains(word)) {
        SoundManager.instance.playClick();
        _setSimorghStatus('این واژه اضافه قبلاً رفته تو صندوق!', SimorghMood.guiding);
      } else {
        HapticFeedback.lightImpact();
        _foundExtraWords.add(word);
        final earnedChest = await widget.progress.recordExtraWord();
        if (earnedChest) {
          SoundManager.instance.playCoin();
          _setSimorghStatus('هورا! صندوق واژه‌های اضافه پر شد و +۲۵ اشرفی گرفتی!', SimorghMood.cheering);
        } else {
          SoundManager.instance.playExtraWord();
          _setSimorghStatus(
            'عالی! «$word» واژه اضافه بود! (${toPersianDigits(widget.progress.extraWordsProgress)} از ۵ تا جایزه)',
            SimorghMood.cheering,
          );
        }
      }
      return;
    }

    HapticFeedback.lightImpact();
    SoundManager.instance.playWordBad();
    if (_tutorialStep == _TutorialStep.swipeFirstWord ||
        _tutorialStep == _TutorialStep.swipeSecondWord) {
      final target = _nextUnsolvedWord() ?? '';
      _setSimorghStatus(
        'نزدیک بود! دنبال نور طلایی برو و ${_formatWordSteps(target)} رو به هم وصل کن.',
        SimorghMood.guiding,
        persist: true,
      );
    } else {
      _setSimorghStatus('واژه «$word» تو این صفحه نیست، یه ترکیب دیگه امتحان کن!', SimorghMood.guiding);
    }
  }

  Future<void> _onStageComplete() async {
    if (_stageCompleted) return;
    _stageCompleted = true;
    final wasTutorial = _tutorialStep != _TutorialStep.none;
    if (wasTutorial) {
      await widget.progress.markTutorialDone();
    }
    final earned = await widget.progress.completeStage(_stageNumber);
    SoundManager.instance.playWin();
    if (!mounted) return;

    setState(() {
      _tutorialStep = _TutorialStep.none;
      _simorghMood = SimorghMood.cheering;
      _simorghMessage = 'دمت گرم قهرمان! مرحله کامل شد!';
    });

    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final isLastStage = _stageNumber >= kZarLevels.length;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: ZarColors.bubbleCream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: const BorderSide(color: ZarColors.gold, width: 3),
          ),
          title: Column(
            children: [
              const SimorghMascot(size: 86, mood: SimorghMood.cheering),
              const SizedBox(height: 6),
              Text(
                wasTutorial
                    ? 'آفرین! تمرین با سیمرغ عالی بود!'
                    : isLastStage
                        ? 'هر ۱۰۰ مرحله زرنگار رو فتح کردی!'
                        : 'مرحله ${toPersianDigits(_stageNumber)} با موفقیت گذشت!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: ZarColors.outlineBrown,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: ZarColors.goldBright.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: ZarColors.goldDeep, width: 1.5),
                ),
                child: Text(
                  '+${toPersianDigits(earned)} اشرفی جایزه گرفتی!',
                  style: const TextStyle(
                    color: ZarColors.outlineBrown,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (wasTutorial) ...[
                const SizedBox(height: 10),
                const Text(
                  'حالا دیگه کامل بلدی! بزن بریم مرحله ۲ و ماجراجویی اصلی رو شروع کنیم.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ZarColors.outlineBrown, fontSize: 13),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ZarColors.tealDeep,
                    side: const BorderSide(color: ZarColors.tealMid, width: 1.6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    SoundManager.instance.playClick();
                    Navigator.pop(ctx);
                    await showRewardedVideoDialog(context, widget.progress, bonusAmount: earned);
                    if (mounted) _goToNextStageOrHome(isLastStage);
                  },
                  icon: const Icon(Icons.ondemand_video_rounded),
                  label: Text(
                    '۲ برابر کردن جایزه (+${toPersianDigits(earned)} اشرفی)',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            JuicyButton(
              label: isLastStage ? 'بازگشت به خانه' : 'مرحله بعدی',
              icon: Icons.arrow_forward_rounded,
              height: 50,
              onTap: () {
                SoundManager.instance.playClick();
                Navigator.pop(ctx);
                _goToNextStageOrHome(isLastStage);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _goToNextStageOrHome(bool isLastStage) async {
    if (widget.progress.shouldShowInterstitial() && mounted) {
      await _showInterstitialAdDialog();
    }
    if (!mounted) return;
    if (isLastStage) {
      Navigator.pop(context);
    } else {
      setState(() {
        _loadStage(_stageNumber + 1);
      });
    }
  }

  Future<void> _showInterstitialAdDialog() async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ZarColors.bubbleCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: ZarColors.gold, width: 2.5),
        ),
        title: const Text(
          'جایگاه تبلیغ بین‌مرحله‌ای تپسل',
          style: TextStyle(color: ZarColors.outlineBrown, fontWeight: FontWeight.w900, fontSize: 16),
        ),
        content: const Text(
          'این تبلیغ فقط هر ۳ مرحله یک‌بار نمایش داده می‌شود.\nبا خرید بسته «حذف تبلیغات» می‌توان آن را برای همیشه برداشت.',
          style: TextStyle(color: ZarColors.outlineBrown),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => StoreScreen(progress: widget.progress)),
              );
            },
            child: const Text('حذف تبلیغات', style: TextStyle(color: ZarColors.tealDeep, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ZarColors.gold,
              foregroundColor: ZarColors.outlineBrown,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ادامه بازی', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  List<MapEntry<int, int>> _getAllHiddenCells() {
    final list = <MapEntry<int, int>>[];
    for (int w = 0; w < _level.words.length; w++) {
      for (int c = 0; c < _level.words[w].length; c++) {
        if (!(_revealedCells[w]?.contains(c) ?? false)) {
          list.add(MapEntry(w, c));
        }
      }
    }
    return list;
  }

  void _showInsufficientAshrafiSheet(int neededCost, String hintName) {
    SoundManager.instance.playWordBad();
    final shortage = neededCost - widget.progress.ashrafi;
    showModalBottomSheet(
      context: context,
      backgroundColor: ZarColors.bubbleCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SimorghMascot(size: 72, mood: SimorghMood.guiding),
              const SizedBox(height: 6),
              const Text(
                'اشرفی کافی نداری!',
                style: TextStyle(
                  color: ZarColors.outlineBrown,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'برای «$hintName» به ${toPersianDigits(shortage)} اشرفی دیگر نیاز داری.\nخودت بازی کن و اشرفی جمع کن، یا ویدیوی رایگان ببین یا از بازارچه اشرفی بگیر!',
                textAlign: TextAlign.center,
                style: const TextStyle(color: ZarColors.outlineBrown, height: 1.5),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ZarColors.tealDeep,
                        side: const BorderSide(color: ZarColors.tealMid, width: 1.8),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        showRewardedVideoDialog(context, widget.progress);
                      },
                      icon: const Icon(Icons.ondemand_video_rounded),
                      label: const Text('+۳۰ رایگان', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ZarColors.gold,
                        foregroundColor: ZarColors.outlineBrown,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => StoreScreen(progress: widget.progress)),
                        );
                      },
                      icon: const Icon(Icons.storefront_rounded),
                      label: const Text('بازارچه اشرفی', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _useBulbHint() async {
    if (_tutorialStep != _TutorialStep.none) {
      SoundManager.instance.playClick();
      _setSimorghStatus('توی مرحله تمرینی نیازی به خرج کردن اشرفی نیست، دنبال نور طلایی برو!', SimorghMood.guiding, persist: true);
      return;
    }
    if (widget.progress.ashrafi < GameProgress.costBulb) {
      _showInsufficientAshrafiSheet(GameProgress.costBulb, 'لامپ راهنما');
      return;
    }
    final hidden = _getAllHiddenCells();
    if (hidden.isEmpty) return;
    await widget.progress.spendAshrafi(GameProgress.costBulb);
    final pick = hidden[Random().nextInt(hidden.length)];
    HapticFeedback.mediumImpact();
    SoundManager.instance.playCoin();
    setState(() {
      _magnifierMode = false;
      _revealedCells[pick.key]!.add(pick.value);
    });
    _setSimorghStatus('بفرما! یه حرف برات با لامپ روشن کردم!', SimorghMood.cheering);
    if (_allWordsSolved()) await _onStageComplete();
  }

  void _toggleMagnifierHint() {
    if (_tutorialStep != _TutorialStep.none) {
      SoundManager.instance.playClick();
      _setSimorghStatus('توی مرحله تمرینی اشرفیت رو نگه دار، با هم راحت حلش می‌کنیم!', SimorghMood.guiding, persist: true);
      return;
    }
    if (_magnifierMode) {
      SoundManager.instance.playClick();
      setState(() => _magnifierMode = false);
      return;
    }
    if (widget.progress.ashrafi < GameProgress.costMagnifier) {
      _showInsufficientAshrafiSheet(GameProgress.costMagnifier, 'ذره‌بین');
      return;
    }
    SoundManager.instance.playClick();
    setState(() => _magnifierMode = true);
    _setSimorghStatus('ذره‌بین فعاله! روی هر خونه خالی که دوست داری بزن تا باز شه.', SimorghMood.guiding, persist: true);
  }

  Future<void> _onTileTapped(int wordIdx, int charIdx) async {
    if (!_magnifierMode) return;
    if (_revealedCells[wordIdx]?.contains(charIdx) ?? false) return;
    final ok = await widget.progress.spendAshrafi(GameProgress.costMagnifier);
    if (!ok) {
      setState(() => _magnifierMode = false);
      return;
    }
    HapticFeedback.mediumImpact();
    SoundManager.instance.playCoin();
    setState(() {
      _magnifierMode = false;
      _revealedCells[wordIdx]!.add(charIdx);
    });
    _setSimorghStatus('انتخاب عالی! خونه دلخواهت باز شد!', SimorghMood.cheering);
    if (_allWordsSolved()) await _onStageComplete();
  }

  Future<void> _useBombHint() async {
    if (_tutorialStep != _TutorialStep.none) {
      SoundManager.instance.playClick();
      _setSimorghStatus('بمب ۳تایی رو بذار برای مراحل سخت‌تر جلوتر!', SimorghMood.guiding, persist: true);
      return;
    }
    if (widget.progress.ashrafi < GameProgress.costBomb) {
      _showInsufficientAshrafiSheet(GameProgress.costBomb, 'بمب راهنما');
      return;
    }
    final hidden = _getAllHiddenCells();
    if (hidden.isEmpty) return;
    await widget.progress.spendAshrafi(GameProgress.costBomb);
    hidden.shuffle(Random());
    final count = min(3, hidden.length);
    HapticFeedback.heavyImpact();
    SoundManager.instance.playWordOk();
    setState(() {
      _magnifierMode = false;
      for (int i = 0; i < count; i++) {
        _revealedCells[hidden[i].key]!.add(hidden[i].value);
      }
    });
    _setSimorghStatus('بوم! ${toPersianDigits(count)} حرف هم‌زمان باز شد!', SimorghMood.cheering);
    if (_allWordsSolved()) await _onStageComplete();
  }

  Future<void> _useGoldenKeyHint() async {
    if (_tutorialStep != _TutorialStep.none) {
      SoundManager.instance.playClick();
      _setSimorghStatus('کلید طلایی خیلی باارزشه، نگهش دار برای مراحل سخت‌تر!', SimorghMood.guiding, persist: true);
      return;
    }
    if (widget.progress.ashrafi < GameProgress.costGoldenKey) {
      _showInsufficientAshrafiSheet(GameProgress.costGoldenKey, 'کلید طلایی');
      return;
    }
    final unsolvedWords = <int>[];
    for (int i = 0; i < _level.words.length; i++) {
      if (!_isWordSolved(i)) unsolvedWords.add(i);
    }
    if (unsolvedWords.isEmpty) return;
    await widget.progress.spendAshrafi(GameProgress.costGoldenKey);
    final wIdx = unsolvedWords[Random().nextInt(unsolvedWords.length)];
    HapticFeedback.heavyImpact();
    SoundManager.instance.playWordOk();
    setState(() {
      _magnifierMode = false;
      for (int c = 0; c < _level.words[wIdx].length; c++) {
        _revealedCells[wIdx]!.add(c);
      }
    });
    _setSimorghStatus('کلید طلایی کارش رو کرد! کل «${_level.words[wIdx]}» باز شد!', SimorghMood.cheering);
    if (_allWordsSolved()) await _onStageComplete();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.progress,
      builder: (context, _) {
        final screenWidth = MediaQuery.of(context).size.width;
        final wheelSize = (screenWidth * 0.62).clamp(205.0, 260.0);
        final highlightHints = _tutorialStep == _TutorialStep.explainHints;

        return Scaffold(
          body: SunburstBackground(
            child: SafeArea(
              child: Column(
                children: [
                  // نوار بالایی صفحه بازی
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                SoundManager.instance.playClick();
                                Navigator.pop(context);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: ZarColors.tealDeep.withOpacity(0.85),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: ZarColors.goldBright, width: 1.6),
                                ),
                                child: const Icon(Icons.arrow_back_rounded, color: ZarColors.goldBright, size: 20),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const SoundControlButtons(),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: ZarColors.tealDeep.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: ZarColors.goldBright, width: 1.5),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _tutorialStep != _TutorialStep.none
                                    ? 'مرحله ۱ (تمرینی)'
                                    : 'مرحله ${toPersianDigits(_stageNumber)}',
                                style: const TextStyle(
                                  color: ZarColors.goldBright,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                _level.chapter,
                                style: TextStyle(
                                  color: ZarColors.tileIvory.withOpacity(0.85),
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AshrafiBadge(
                          amount: widget.progress.ashrafi,
                          onTap: () {
                            SoundManager.instance.playClick();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StoreScreen(progress: widget.progress),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // نوار صندوق کلمات اضافه
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: ZarColors.tealDeep.withOpacity(0.72),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: ZarColors.goldBright.withOpacity(0.45)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, color: ZarColors.goldBright, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'صندوق واژه‌های اضافه (${toPersianDigits(widget.progress.extraWordsProgress)}/۵)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: ZarColors.tileIvory,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: widget.progress.extraWordsProgress /
                                    GameProgress.extraWordsTarget,
                                minHeight: 7,
                                backgroundColor: Colors.black26,
                                valueColor: const AlwaysStoppedAnimation<Color>(ZarColors.gold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '+۲۵',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: ZarColors.goldBright,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // حباب راهنمای سیمرغ کوچولو
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 5, 14, 2),
                    child: SimorghSpeechBubble(
                      mood: _simorghMood,
                      message: _simorghMessage,
                      actionLabel: _tutorialStep == _TutorialStep.intro
                          ? 'بزن بریم!'
                          : _tutorialStep == _TutorialStep.explainHints
                              ? 'فهمیدم، ادامه!'
                              : null,
                      onActionTap: _tutorialStep == _TutorialStep.intro
                          ? _advanceTutorialFromIntro
                          : _tutorialStep == _TutorialStep.explainHints
                              ? _advanceTutorialFromHints
                              : null,
                    ),
                  ),

                  // جدول کاشی‌های سه‌بعدی کلمات
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_level.words.length, (wIdx) {
                            final word = _level.words[wIdx];
                            final solved = _isWordSolved(wIdx);
                            final tileSize =
                                (screenWidth / (word.length + 3.1)).clamp(35.0, 48.0);
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(word.length, (cIdx) {
                                  final isShown =
                                      _revealedCells[wIdx]?.contains(cIdx) ?? false;
                                  return GestureDetector(
                                    onTap: () => _onTileTapped(wIdx, cIdx),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 220),
                                      width: tileSize,
                                      height: tileSize,
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      decoration: BoxDecoration(
                                        gradient: isShown
                                            ? LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: solved
                                                    ? [ZarColors.goldBright, ZarColors.gold]
                                                    : [ZarColors.tileIvory, const Color(0xFFFFF0C2)],
                                              )
                                            : null,
                                        color: isShown
                                            ? null
                                            : ZarColors.tealDeep.withOpacity(0.72),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: _magnifierMode && !isShown
                                              ? ZarColors.mint
                                              : isShown
                                                  ? ZarColors.outlineBrown
                                                  : ZarColors.goldBright.withOpacity(0.65),
                                          width: _magnifierMode && !isShown ? 2.6 : 1.8,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: isShown
                                                ? ZarColors.goldDeep.withOpacity(0.6)
                                                : Colors.black26,
                                            offset: const Offset(0, 3),
                                            blurRadius: 1,
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          isShown ? word[cIdx] : '',
                                          style: const TextStyle(
                                            color: ZarColors.outlineBrown,
                                            fontSize: 21,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),

                  // نمایش کلمه در حال کشیدن
                  SizedBox(
                    height: 36,
                    child: Center(
                      child: _selectedIndices.isNotEmpty
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [ZarColors.goldBright, ZarColors.gold],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: ZarColors.outlineBrown, width: 2),
                                boxShadow: const [
                                  BoxShadow(
                                    color: ZarColors.outlineBrown,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                _currentFormedWord,
                                style: const TextStyle(
                                  color: ZarColors.outlineBrown,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // چرخ حروف شاد با نور راهنمای سیمرغ
                  SizedBox(
                    width: wheelSize,
                    height: wheelSize,
                    child: GestureDetector(
                      onPanStart: (d) => _handleWheelTouch(d.localPosition, wheelSize),
                      onPanUpdate: (d) => _handleWheelTouch(d.localPosition, wheelSize),
                      onPanEnd: (_) => _handleWheelRelease(),
                      child: AnimatedBuilder(
                        animation: _guideAnimController,
                        builder: (context, _) {
                          final offsets = _letterOffsets(_wheelLetters.length, wheelSize);
                          final guideIndices = _activeTutorialIndices;
                          return Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _JoyfulWheelPainter(
                                    offsets: offsets,
                                    selectedIndices: _selectedIndices,
                                    dragPosition: _dragPosition,
                                    tutorialPathIndices: guideIndices,
                                    tutorialProgress: _guideAnimController.value,
                                  ),
                                ),
                              ),
                              Center(
                                child: GestureDetector(
                                  onTap: _shuffleWheel,
                                  child: Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [ZarColors.tealBright, ZarColors.tealDeep],
                                      ),
                                      border: Border.all(color: ZarColors.goldBright, width: 2),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 6,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.shuffle_rounded,
                                      color: ZarColors.goldBright,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                              ...List.generate(_wheelLetters.length, (i) {
                                final selected = _selectedIndices.contains(i);
                                final isFirstGuide =
                                    guideIndices.isNotEmpty && guideIndices.first == i && !selected;
                                final nodeDiameter = wheelSize * 0.23;
                                return Positioned(
                                  left: offsets[i].dx - nodeDiameter / 2,
                                  top: offsets[i].dy - nodeDiameter / 2,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 110),
                                    width: nodeDiameter,
                                    height: nodeDiameter,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: selected
                                          ? const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [ZarColors.goldBright, ZarColors.gold],
                                            )
                                          : const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [Colors.white, ZarColors.tileIvory],
                                            ),
                                      border: Border.all(
                                        color: selected
                                            ? ZarColors.outlineBrown
                                            : isFirstGuide
                                                ? ZarColors.coral
                                                : ZarColors.goldDeep,
                                        width: selected || isFirstGuide ? 3 : 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: selected
                                              ? ZarColors.goldBright.withOpacity(0.8)
                                              : isFirstGuide
                                                  ? ZarColors.coral.withOpacity(0.7)
                                                  : ZarColors.tileShadow,
                                          blurRadius: selected || isFirstGuide ? 12 : 2,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        _wheelLetters[i],
                                        style: const TextStyle(
                                          color: ZarColors.outlineBrown,
                                          fontSize: 24,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // نوار ۴ راهنما + دکمه ویدیوی رایگان
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                    decoration: BoxDecoration(
                      color: highlightHints
                          ? ZarColors.goldBright.withOpacity(0.28)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                      border: highlightHints
                          ? Border.all(color: ZarColors.goldBright, width: 2.5)
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _HintButton(
                          icon: Icons.lightbulb_rounded,
                          label: 'لامپ',
                          cost: GameProgress.costBulb,
                          canAfford: widget.progress.ashrafi >= GameProgress.costBulb,
                          onTap: _useBulbHint,
                        ),
                        _HintButton(
                          icon: Icons.search_rounded,
                          label: 'ذره‌بین',
                          cost: GameProgress.costMagnifier,
                          canAfford: widget.progress.ashrafi >= GameProgress.costMagnifier,
                          active: _magnifierMode,
                          onTap: _toggleMagnifierHint,
                        ),
                        _HintButton(
                          icon: Icons.flare_rounded,
                          label: 'بمب ۳تایی',
                          cost: GameProgress.costBomb,
                          canAfford: widget.progress.ashrafi >= GameProgress.costBomb,
                          onTap: _useBombHint,
                        ),
                        _HintButton(
                          icon: Icons.vpn_key_rounded,
                          label: 'کلید طلایی',
                          cost: GameProgress.costGoldenKey,
                          canAfford: widget.progress.ashrafi >= GameProgress.costGoldenKey,
                          onTap: _useGoldenKeyHint,
                        ),
                        _FreeVideoMiniButton(
                          onTap: () {
                            SoundManager.instance.playClick();
                            showRewardedVideoDialog(context, widget.progress);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _JoyfulWheelPainter extends CustomPainter {
  final List<Offset> offsets;
  final List<int> selectedIndices;
  final Offset? dragPosition;
  final List<int> tutorialPathIndices;
  final double tutorialProgress;

  _JoyfulWheelPainter({
    required this.offsets,
    required this.selectedIndices,
    required this.dragPosition,
    required this.tutorialPathIndices,
    required this.tutorialProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 4;

    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          ZarColors.bubbleCream.withOpacity(0.95),
          const Color(0xFFFFE7A8).withOpacity(0.92),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius));
    canvas.drawCircle(center, outerRadius, bgPaint);

    canvas.drawCircle(
      center,
      outerRadius,
      Paint()
        ..color = ZarColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawCircle(
      center,
      outerRadius + 2,
      Paint()
        ..color = ZarColors.outlineBrown.withOpacity(0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    if (selectedIndices.isEmpty && tutorialPathIndices.length >= 2) {
      final guidePath = Path();
      final p0 = offsets[tutorialPathIndices.first];
      guidePath.moveTo(p0.dx, p0.dy);
      for (int i = 1; i < tutorialPathIndices.length; i++) {
        final pt = offsets[tutorialPathIndices[i]];
        guidePath.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(
        guidePath,
        Paint()
          ..color = ZarColors.coral.withOpacity(0.32)
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );

      final segments = tutorialPathIndices.length - 1;
      final scaled = tutorialProgress * segments;
      final segIdx = scaled.floor().clamp(0, segments - 1);
      final segT = (scaled - segIdx).clamp(0.0, 1.0);
      final a = offsets[tutorialPathIndices[segIdx]];
      final b = offsets[tutorialPathIndices[segIdx + 1]];
      final dot = Offset.lerp(a, b, segT)!;

      canvas.drawCircle(dot, 15, Paint()..color = ZarColors.coral.withOpacity(0.35));
      canvas.drawCircle(dot, 8, Paint()..color = ZarColors.coral);
      canvas.drawCircle(dot, 3.5, Paint()..color = Colors.white);
    }

    if (selectedIndices.isNotEmpty) {
      final path = Path();
      final first = offsets[selectedIndices.first];
      path.moveTo(first.dx, first.dy);
      for (int i = 1; i < selectedIndices.length; i++) {
        final pt = offsets[selectedIndices[i]];
        path.lineTo(pt.dx, pt.dy);
      }
      if (dragPosition != null) {
        path.lineTo(dragPosition!.dx, dragPosition!.dy);
      }

      canvas.drawPath(
        path,
        Paint()
          ..color = ZarColors.outlineBrown.withOpacity(0.55)
          ..strokeWidth = 11
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = ZarColors.gold
          ..strokeWidth = 6.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _JoyfulWheelPainter oldDelegate) => true;
}

// ============================================================
// بازارچه اشرفی (۶ بسته + حذف تبلیغات)
// ============================================================
class StoreScreen extends StatelessWidget {
  final GameProgress progress;

  const StoreScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final visiblePacks = kStorePacks.where((p) {
          if (p.isStarter && progress.starterPurchased) return false;
          if (p.sku == 'zarnegar_remove_ads' && progress.adsRemoved) return false;
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: ZarColors.tealDeep,
            foregroundColor: ZarColors.goldBright,
            title: const Text('بازارچه اشرفی', style: TextStyle(fontWeight: FontWeight.w900)),
            actions: [
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Center(child: AshrafiBadge(amount: progress.ashrafi)),
              ),
            ],
          ),
          body: SunburstBackground(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ZarColors.bubbleCream,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: ZarColors.mint, width: 2.5),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      const SimorghMascot(size: 56, mood: SimorghMood.cheering),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'اشرفی رایگان با ویدیو',
                              style: TextStyle(
                                color: ZarColors.outlineBrown,
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              'هر ویدیو = +۳۰ اشرفی هدیه فوری',
                              style: TextStyle(
                                color: ZarColors.tealDeep,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ZarColors.mint,
                          foregroundColor: ZarColors.outlineBrown,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          SoundManager.instance.playClick();
                          showRewardedVideoDialog(context, progress);
                        },
                        child: const Text('دریافت', style: TextStyle(fontWeight: FontWeight.w900)),
                      ),
                    ],
                  ),
                ),
                ...visiblePacks.map((pack) {
                  final highlighted = pack.badge != null;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ZarColors.bubbleCream,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: highlighted ? ZarColors.gold : ZarColors.tealMid,
                        width: highlighted ? 2.8 : 1.5,
                      ),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [ZarColors.goldBright, ZarColors.gold],
                            ),
                            border: Border.all(color: ZarColors.outlineBrown, width: 2),
                          ),
                          child: Icon(
                            pack.ashrafi == 0
                                ? Icons.block_rounded
                                : Icons.monetization_on_rounded,
                            color: ZarColors.outlineBrown,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      pack.title,
                                      style: const TextStyle(
                                        color: ZarColors.outlineBrown,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  if (pack.badge != null) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: ZarColors.coral,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        pack.badge!,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              if (pack.ashrafi > 0)
                                Text(
                                  '${toPersianDigits(pack.ashrafi)} اشرفی',
                                  style: const TextStyle(
                                    color: ZarColors.goldDeep,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                              Text(
                                pack.subtitle,
                                style: TextStyle(
                                  color: ZarColors.outlineBrown.withOpacity(0.75),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ZarColors.gold,
                            foregroundColor: ZarColors.outlineBrown,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () {
                            SoundManager.instance.playClick();
                            _confirmTestPurchase(context, pack);
                          },
                          child: Text(
                            pack.priceToman,
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Text(
                  'حالت آزمایشی فعال است: پس از ثبت بازی در پیشخوان بازار یا مایکت، درگاه پولاکی جایگزین می‌شود.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ZarColors.tileIvory.withOpacity(0.85), fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmTestPurchase(BuildContext context, StorePack pack) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ZarColors.bubbleCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: ZarColors.gold, width: 2.5),
        ),
        title: Text(
          pack.title,
          style: const TextStyle(color: ZarColors.outlineBrown, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'شناسه محصول (SKU): ${pack.sku}\nمبلغ: ${pack.priceToman}\n\nآیا خرید آزمایشی انجام شود؟',
          style: const TextStyle(color: ZarColors.outlineBrown),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('انصراف', style: TextStyle(color: ZarColors.outlineBrown)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ZarColors.gold,
              foregroundColor: ZarColors.outlineBrown,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('تایید خرید تست', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await progress.applyPurchase(pack);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: ZarColors.tealDeep,
            content: Text(
              'خرید «${pack.title}» با موفقیت انجام شد!',
              style: const TextStyle(color: ZarColors.goldBright, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }
    }
  }
}

// ============================================================
// دیالوگ تبلیغ ویدیویی جایزه‌دار
// ============================================================
Future<void> showRewardedVideoDialog(
  BuildContext context,
  GameProgress progress, {
  int? bonusAmount,
}) async {
  final reward = bonusAmount ?? GameProgress.rewardVideoAshrafi;
  int secondsLeft = 3;
  Timer? timer;

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setLocalState) {
          timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
            if (secondsLeft > 1) {
              setLocalState(() => secondsLeft--);
            } else {
              t.cancel();
              setLocalState(() => secondsLeft = 0);
            }
          });
          return AlertDialog(
            backgroundColor: ZarColors.bubbleCream,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: ZarColors.tealBright, width: 3),
            ),
            title: const Row(
              children: [
                Icon(Icons.ondemand_video_rounded, color: ZarColors.tealDeep),
                SizedBox(width: 8),
                Text(
                  'تبلیغ جایزه‌دار تپسل',
                  style: TextStyle(
                    color: ZarColors.outlineBrown,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'در نسخه نهایی، ویدیوی تبلیغاتی تپسل اینجا پخش می‌شود.',
                  style: TextStyle(color: ZarColors.outlineBrown),
                ),
                const SizedBox(height: 14),
                Text(
                  secondsLeft > 0
                      ? 'صبر کن: ${toPersianDigits(secondsLeft)} ثانیه...'
                      : 'جایزه +${toPersianDigits(reward)} اشرفی آماده دریافت است!',
                  style: const TextStyle(
                    color: ZarColors.goldDeep,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: secondsLeft == 0 ? ZarColors.gold : Colors.grey.shade400,
                  foregroundColor: ZarColors.outlineBrown,
                ),
                onPressed: secondsLeft == 0
                    ? () async {
                        await progress.addAshrafi(reward);
                        if (ctx.mounted) Navigator.pop(ctx);
                      }
                    : null,
                child: Text(
                  'دریافت +${toPersianDigits(reward)} اشرفی',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          );
        },
      );
    },
  );
  timer?.cancel();
}

// ============================================================
// دکمه‌های قطع و وصل صدا و موزیک
// ============================================================
class SoundControlButtons extends StatelessWidget {
  const SoundControlButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final sm = SoundManager.instance;
    return AnimatedBuilder(
      animation: sm,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _MiniIconButton(
              icon: sm.musicEnabled
                  ? Icons.music_note_rounded
                  : Icons.music_off_rounded,
              active: sm.musicEnabled,
              onTap: sm.toggleMusic,
            ),
            const SizedBox(width: 5),
            _MiniIconButton(
              icon: sm.sfxEnabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              active: sm.sfxEnabled,
              onTap: sm.toggleSfx,
            ),
          ],
        );
      },
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _MiniIconButton({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: active
              ? ZarColors.tealDeep.withOpacity(0.88)
              : Colors.black38,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? ZarColors.goldBright : Colors.white38,
            width: 1.4,
          ),
        ),
        child: Icon(
          icon,
          color: active ? ZarColors.goldBright : Colors.white54,
          size: 18,
        ),
      ),
    );
  }
}

// ============================================================
// کاراکتر متحرک سیمرغ کوچولو + حباب پیام راهنما
// ============================================================
enum SimorghMood { happy, guiding, cheering }

class SimorghMascot extends StatefulWidget {
  final double size;
  final SimorghMood mood;

  const SimorghMascot({
    super.key,
    required this.size,
    this.mood = SimorghMood.happy,
  });

  @override
  State<SimorghMascot> createState() => _SimorghMascotState();
}

class _SimorghMascotState extends State<SimorghMascot>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatCtrl,
      builder: (context, child) {
        final dy = (sin(_floatCtrl.value * pi) - 0.5) * 6;
        return Transform.translate(
          offset: Offset(0, dy),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _SimorghPainter(mood: widget.mood),
            ),
          ),
        );
      },
    );
  }
}

class _SimorghPainter extends CustomPainter {
  final SimorghMood mood;
  _SimorghPainter({required this.mood});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w * 0.5, h * 0.55);

    canvas.drawCircle(
      c,
      w * 0.46,
      Paint()
        ..shader = RadialGradient(
          colors: [
            ZarColors.goldBright.withOpacity(0.55),
            ZarColors.goldBright.withOpacity(0.0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.46)),
    );

    final wingLift = mood == SimorghMood.cheering ? -h * 0.08 : 0.0;

    void drawWing(bool isRight) {
      final dir = isRight ? 1.0 : -1.0;
      final wingPath = Path()
        ..moveTo(c.dx + dir * w * 0.14, c.dy + h * 0.02)
        ..quadraticBezierTo(
          c.dx + dir * w * 0.48,
          c.dy - h * 0.12 + wingLift,
          c.dx + dir * w * 0.42,
          c.dy + h * 0.14 + wingLift * 0.5,
        )
        ..quadraticBezierTo(
          c.dx + dir * w * 0.28,
          c.dy + h * 0.24,
          c.dx + dir * w * 0.12,
          c.dy + h * 0.16,
        )
        ..close();

      canvas.drawPath(
        wingPath,
        Paint()
          ..shader = LinearGradient(
            colors: const [ZarColors.tealBright, ZarColors.coral, ZarColors.goldBright],
            begin: isRight ? Alignment.centerLeft : Alignment.centerRight,
            end: isRight ? Alignment.centerRight : Alignment.centerLeft,
          ).createShader(Rect.fromLTWH(0, 0, w, h)),
      );
      canvas.drawPath(
        wingPath,
        Paint()
          ..color = ZarColors.outlineBrown
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(1.4, w * 0.022),
      );
    }

    drawWing(false);
    drawWing(true);

    final crestColors = [ZarColors.coral, ZarColors.goldBright, ZarColors.tealBright];
    for (int i = -1; i <= 1; i++) {
      final angle = -pi / 2 + i * 0.32;
      final tip = Offset(c.dx + cos(angle) * w * 0.22, c.dy - h * 0.25 + sin(angle) * h * 0.22);
      canvas.drawLine(
        Offset(c.dx, c.dy - h * 0.26),
        tip,
        Paint()
          ..color = crestColors[i + 1]
          ..strokeWidth = max(3.0, w * 0.075)
          ..strokeCap = StrokeCap.round,
      );
    }

    final bodyRect = Rect.fromCenter(center: Offset(c.dx, c.dy + h * 0.12), width: w * 0.48, height: h * 0.42);
    canvas.drawOval(bodyRect, Paint()..color = ZarColors.tealBright);
    canvas.drawOval(
      bodyRect,
      Paint()
        ..color = ZarColors.outlineBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.4, w * 0.022),
    );

    final bellyRect = Rect.fromCenter(center: Offset(c.dx, c.dy + h * 0.15), width: w * 0.30, height: h * 0.28);
    canvas.drawOval(bellyRect, Paint()..color = const Color(0xFFFFE0B5));

    canvas.drawCircle(Offset(c.dx, c.dy + h * 0.17), w * 0.065, Paint()..color = ZarColors.gold);
    canvas.drawCircle(
      Offset(c.dx, c.dy + h * 0.17),
      w * 0.065,
      Paint()
        ..color = ZarColors.outlineBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, w * 0.015),
    );

    final headCenter = Offset(c.dx, c.dy - h * 0.10);
    final headR = w * 0.23;
    canvas.drawCircle(headCenter, headR, Paint()..color = const Color(0xFF47C5CE));
    canvas.drawCircle(
      Offset(headCenter.dx, headCenter.dy + headR * 0.2),
      headR * 0.78,
      Paint()..color = const Color(0xFFFFE5C2),
    );
    canvas.drawCircle(
      headCenter,
      headR,
      Paint()
        ..color = ZarColors.outlineBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.4, w * 0.022),
    );

    final crownPath = Path()
      ..moveTo(headCenter.dx - w * 0.11, headCenter.dy - headR * 0.78)
      ..lineTo(headCenter.dx - w * 0.08, headCenter.dy - headR * 1.22)
      ..lineTo(headCenter.dx, headCenter.dy - headR * 0.96)
      ..lineTo(headCenter.dx + w * 0.08, headCenter.dy - headR * 1.22)
      ..lineTo(headCenter.dx + w * 0.11, headCenter.dy - headR * 0.78)
      ..close();
    canvas.drawPath(crownPath, Paint()..color = ZarColors.gold);
    canvas.drawPath(
      crownPath,
      Paint()
        ..color = ZarColors.outlineBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.2, w * 0.018),
    );
    canvas.drawCircle(
      Offset(headCenter.dx, headCenter.dy - headR * 0.92),
      w * 0.024,
      Paint()..color = ZarColors.jewelBlue,
    );

    for (final dir in [-1.0, 1.0]) {
      final eyeCenter = Offset(headCenter.dx + dir * w * 0.095, headCenter.dy - h * 0.01);
      canvas.drawCircle(eyeCenter, w * 0.052, Paint()..color = ZarColors.outlineBrown);
      canvas.drawCircle(
        Offset(eyeCenter.dx - w * 0.016, eyeCenter.dy - w * 0.018),
        w * 0.018,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(headCenter.dx + dir * w * 0.14, headCenter.dy + h * 0.05),
        w * 0.036,
        Paint()..color = ZarColors.coral.withOpacity(0.45),
      );
    }

    final beakPath = Path()
      ..moveTo(headCenter.dx - w * 0.05, headCenter.dy + h * 0.03)
      ..lineTo(headCenter.dx + w * 0.05, headCenter.dy + h * 0.03)
      ..lineTo(headCenter.dx, headCenter.dy + h * (mood == SimorghMood.cheering ? 0.12 : 0.095))
      ..close();
    canvas.drawPath(beakPath, Paint()..color = ZarColors.gold);
    canvas.drawPath(
      beakPath,
      Paint()
        ..color = ZarColors.outlineBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.2, w * 0.016),
    );
  }

  @override
  bool shouldRepaint(covariant _SimorghPainter oldDelegate) => oldDelegate.mood != mood;
}

class SimorghSpeechBubble extends StatelessWidget {
  final String message;
  final SimorghMood mood;
  final bool showAvatar;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const SimorghSpeechBubble({
    super.key,
    required this.message,
    this.mood = SimorghMood.happy,
    this.showAvatar = true,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showAvatar) ...[
          SimorghMascot(size: 56, mood: mood),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              color: ZarColors.bubbleCream,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ZarColors.gold, width: 2.2),
              boxShadow: [
                BoxShadow(
                  color: ZarColors.outlineBrown.withOpacity(0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message,
                  style: const TextStyle(
                    color: ZarColors.outlineBrown,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                  ),
                ),
                if (actionLabel != null && onActionTap != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ZarColors.coral,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: onActionTap,
                      child: Text(
                        actionLabel!,
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// پس‌زمینه خورشیدی فیروزه‌ای-طلایی + لوگوی سه‌بعدی و دکمه‌های شاد
// ============================================================
class SunburstBackground extends StatelessWidget {
  final Widget child;
  const SunburstBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.15),
          radius: 1.05,
          colors: [
            Color(0xFF47C7CE),
            ZarColors.tealMid,
            ZarColors.tealDeep,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _SunburstRaysPainter()),
          ),
          child,
        ],
      ),
    );
  }
}

class _SunburstRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.42);
    final maxR = sqrt(size.width * size.width + size.height * size.height);
    const rayCount = 16;

    final rayPaint = Paint()..color = ZarColors.sunGlow.withOpacity(0.10);
    for (int i = 0; i < rayCount; i++) {
      final a1 = (2 * pi * i / rayCount);
      final a2 = a1 + (pi / rayCount);
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(center.dx + maxR * cos(a1), center.dy + maxR * sin(a1))
        ..lineTo(center.dx + maxR * cos(a2), center.dy + maxR * sin(a2))
        ..close();
      canvas.drawPath(path, rayPaint);
    }

    canvas.drawCircle(
      center,
      size.width * 0.52,
      Paint()
        ..shader = RadialGradient(
          colors: [
            ZarColors.sunGlow.withOpacity(0.28),
            ZarColors.sunGlow.withOpacity(0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.52)),
    );

    final sparkles = [
      Offset(size.width * 0.14, size.height * 0.18),
      Offset(size.width * 0.86, size.height * 0.22),
      Offset(size.width * 0.18, size.height * 0.65),
      Offset(size.width * 0.84, size.height * 0.70),
      Offset(size.width * 0.72, size.height * 0.12),
    ];
    final starPaint = Paint()..color = ZarColors.goldBright.withOpacity(0.55);
    for (final s in sparkles) {
      canvas.drawCircle(s, 3.2, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Zarnegar3DLogo extends StatelessWidget {
  const _Zarnegar3DLogo();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          'زرنگار',
          style: TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w900,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 9
              ..color = ZarColors.outlineBrown,
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ZarColors.goldBright, ZarColors.gold, ZarColors.goldDeep],
          ).createShader(bounds),
          child: const Text(
            'زرنگار',
            style: TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class JuicyButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final double height;

  const JuicyButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ZarColors.goldBright, ZarColors.gold],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ZarColors.outlineBrown, width: 2.4),
          boxShadow: const [
            BoxShadow(
              color: ZarColors.goldDeep,
              offset: Offset(0, 5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: ZarColors.outlineBrown, size: 28),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: ZarColors.outlineBrown,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AshrafiBadge extends StatelessWidget {
  final int amount;
  final VoidCallback? onTap;

  const AshrafiBadge({super.key, required this.amount, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: ZarColors.bubbleCream,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ZarColors.gold, width: 2.2),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.monetization_on_rounded, color: ZarColors.goldDeep, size: 19),
            const SizedBox(width: 4),
            Text(
              toPersianDigits(amount),
              style: const TextStyle(
                color: ZarColors.outlineBrown,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 3),
              const Icon(Icons.add_circle_rounded, color: ZarColors.tealMid, size: 17),
            ],
          ],
        ),
      ),
    );
  }
}

class _TopPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlight;

  const _TopPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: highlight ? ZarColors.coral : ZarColors.tealDeep.withOpacity(0.85),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ZarColors.goldBright, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SecondaryActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: ZarColors.tealDeep.withOpacity(0.84),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 1.8),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HintButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int cost;
  final bool canAfford;
  final bool active;
  final VoidCallback onTap;

  const _HintButton({
    required this.icon,
    required this.label,
    required this.cost,
    required this.canAfford,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: Opacity(
        opacity: canAfford ? 1.0 : 0.62,
        child: Container(
          width: 63,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? ZarColors.mint : ZarColors.bubbleCream,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: active
                  ? ZarColors.outlineBrown
                  : canAfford
                      ? ZarColors.gold
                      : Colors.grey.shade400,
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(color: Colors.black26, offset: Offset(0, 3), blurRadius: 1),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                canAfford ? icon : Icons.lock_rounded,
                color: ZarColors.outlineBrown,
                size: 20,
              ),
              const SizedBox(height: 1),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: ZarColors.outlineBrown,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                toPersianDigits(cost),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: ZarColors.goldDeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FreeVideoMiniButton extends StatelessWidget {
  final VoidCallback onTap;
  const _FreeVideoMiniButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: Container(
        width: 63,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: ZarColors.coral,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: ZarColors.outlineBrown, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black26, offset: Offset(0, 3), blurRadius: 1),
          ],
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 20),
            SizedBox(height: 1),
            Text(
              'رایگان',
              style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            Text(
              '+۳۰',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: ZarColors.goldBright,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
