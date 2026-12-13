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

// پالت رنگی گرم و اصیل (دفتر کاهی، چوب گردو، برنز کهنه و فرش ایرانی)
class ZarColors {
  static const Color deskDark = Color(0xFF1E130B);
  static const Color rugCrimson = Color(0xFF6B1E1A);
  static const Color rugTeal = Color(0xFF194542);
  static const Color woodLight = Color(0xFF8C5A32);
  static const Color woodMid = Color(0xFF5D371B);
  static const Color woodDark = Color(0xFF351D0D);
  static const Color woodFrame = Color(0xFF261409);
  static const Color bronzeLight = Color(0xFFE0B06A);
  static const Color bronzeMid = Color(0xFFA87236);
  static const Color bronzeDark = Color(0xFF5E3916);
  static const Color paperLight = Color(0xFFF3E6CE);
  static const Color paperMid = Color(0xFFE5D2B2);
  static const Color paperEdge = Color(0xFFCBB18B);
  static const Color slotTan = Color(0xFFCBB28D);
  static const Color slotSolved = Color(0xFFDEC8A4);
  static const Color cardCream = Color(0xFFFBF3E0);
  static const Color cardBorder = Color(0xFFD2B27C);
  static const Color ink = Color(0xFF23160D);
  static const Color goldBright = Color(0xFFFFD66B);
  static const Color gold = Color(0xFFE8A42C);
  static const Color goldDark = Color(0xFFA66810);
  static const Color leafGreen = Color(0xFF64B83A);
  static const Color leafGreenDark = Color(0xFF3A7D1E);
  static const Color alertRed = Color(0xFFC94A38);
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
        scaffoldBackgroundColor: ZarColors.deskDark,
        colorScheme: const ColorScheme.dark(
          primary: ZarColors.gold,
          secondary: ZarColors.leafGreen,
          surface: ZarColors.woodDark,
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
// موتور صوتی کامل (صدا برای همه آیتم‌ها + موزیک آرامش‌بخش)
// ============================================================
class SoundManager extends ChangeNotifier {
  SoundManager._();
  static final SoundManager instance = SoundManager._();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final List<AudioPlayer> _sfxPool = List.generate(6, (_) => AudioPlayer());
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
      await _bgmPlayer.setVolume(0.24);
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
  void playClick() => _playSfx('click.wav', volume: 0.70);
  void playShuffle() => _playSfx('shuffle.wav', volume: 0.84);
  void playTick() => _playSfx('tick.wav', volume: 0.64);
  void playPooch() => _playSfx('pooch.wav', volume: 0.82);
  void playHint() => _playSfx('hint.wav', volume: 0.86);
  void playMagic() => _playSfx('magic.wav', volume: 0.88);
  void playWordOk() => _playSfx('word_ok.wav', volume: 0.88);
  void playExtraWord() => _playSfx('extra_word.wav', volume: 0.85);
  void playWordBad() => _playSfx('word_bad.wav', volume: 0.74);
  void playCoin() => _playSfx('coin.wav', volume: 0.86);
  void playWin() => _playSfx('win.wav', volume: 0.92);
}

// ============================================================
// ۱۰۰ مرحله کامل فارسی (۵ دفتر × ۲۰ مرحله)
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
const String _ch5 = 'دفتر پنجم: هفت‌خان';

const List<ZarLevel> kZarLevels = [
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
// گردونه شانس روزانه (۲۰ تا ۱۰۰ اشرفی + پوچ)
// ============================================================
class WheelSlice {
  final String label;
  final int reward; // 0 = پوچ
  final Color color;
  final int weight;

  const WheelSlice({
    required this.label,
    required this.reward,
    required this.color,
    required this.weight,
  });
}

const List<WheelSlice> kWheelSlices = [
  WheelSlice(label: '۲۰', reward: 20, color: Color(0xFF7D4F2A), weight: 22),
  WheelSlice(label: 'پوچ', reward: 0, color: Color(0xFF3E2617), weight: 11),
  WheelSlice(label: '۴۰', reward: 40, color: Color(0xFFC4822B), weight: 16),
  WheelSlice(label: '۶۰', reward: 60, color: Color(0xFF28584F), weight: 10),
  WheelSlice(label: 'پوچ', reward: 0, color: Color(0xFF6B2A22), weight: 11),
  WheelSlice(label: '۸۰', reward: 80, color: Color(0xFFB36D22), weight: 6),
  WheelSlice(label: '۳۰', reward: 30, color: Color(0xFF6E4726), weight: 20),
  WheelSlice(label: '۱۰۰', reward: 100, color: Color(0xFFE8A42C), weight: 4),
];

// ============================================================
// بسته‌های بازارچه اشرفی (۶ بسته + حذف تبلیغات)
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
    title: 'بسته خوش‌آمدگویی',
    subtitle: 'فقط یک‌بار خرید با ۷۵٪ تخفیف ویژه شروع',
    ashrafi: 400,
    priceToman: '۱۹,۰۰۰ تومان',
    badge: 'ویژه شروع',
    isStarter: true,
  ),
  StorePack(
    sku: 'zarnegar_eco',
    title: 'بسته اقتصادی',
    subtitle: 'مناسب برای عبور سریع از مراحل چالشی',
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
    subtitle: 'محبوب‌ترین انتخاب بازیکنان زرنگار',
    ashrafi: 2000,
    priceToman: '۱۱۹,۰۰۰ تومان',
    badge: 'پرفروش‌ترین',
  ),
  StorePack(
    sku: 'zarnegar_royal',
    title: 'خزانه شاهانه',
    subtitle: 'ذخیره کامل برای مراحل پیشرفته و لیگ‌ها',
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
    subtitle: 'بازی آرام و بدون تبلیغات بین‌مرحله‌ای',
    ashrafi: 0,
    priceToman: '۶۹,۰۰۰ تومان',
    removesAds: true,
  ),
];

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
  static const int bonusWordReward = 5;
  static const int extraWordsTarget = 5;
  static const int extraWordsReward = 25;

  int ashrafi = 120;
  int unlockedStage = 1;
  int extraWordsProgress = 0;
  bool adsRemoved = false;
  bool starterPurchased = false;
  bool tutorialDone = false;
  String lastWheelDate = '';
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
    lastWheelDate = prefs.getString('zar_wheel_date') ?? '';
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
    await prefs.setString('zar_wheel_date', lastWheelDate);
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

  bool get canSpinDailyWheel => lastWheelDate != _todayKey();

  Future<void> finishWheelSpin(int wonAmount, {required bool usedFreeDaily}) async {
    if (usedFreeDaily) {
      lastWheelDate = _todayKey();
    }
    if (wonAmount > 0) {
      ashrafi += wonAmount;
    }
    await _save();
    notifyListeners();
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
    // TODO: اتصال به flutter_poolakey پس از ثبت بازی در پیشخوان بازار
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
// صفحه ریشه (مدیریت صدا هنگام رفتن به پس‌زمینه)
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
              child: CircularProgressIndicator(color: ZarColors.gold),
            ),
          );
        }
        return HomeScreen(progress: _progress);
      },
    );
  }
}

// ============================================================
// صفحه اصلی گرم و اصیل (میز چوبی، دفتر دیوان و نشان سیمرغ)
// ============================================================
class HomeScreen extends StatelessWidget {
  final GameProgress progress;

  const HomeScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final currentLevel =
        kZarLevels[(progress.unlockedStage - 1).clamp(0, kZarLevels.length - 1)];
    final isFirstTime = !progress.tutorialDone;
    final chapterProgress = ((progress.unlockedStage - 1) % 20) + 1;

    return Scaffold(
      body: PersianDeskBackground(
        child: SafeArea(
          child: Column(
            children: [
              // نوار چوبی بالا دقیقاً هم‌سبک صفحه بازی
              _WoodenTopBar(
                ashrafi: progress.ashrafi,
                stageNumber: progress.unlockedStage,
                chapterStep: chapterProgress,
                onAddCoins: () {
                  SoundManager.instance.playClick();
                  _openStore(context);
                },
                onSettingsTap: () {
                  SoundManager.instance.playClick();
                  showSettingsDialog(context, progress);
                },
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    children: [
                      const Spacer(),

                      // جلد دفترچه کاهی زرنگار با نشان سیمرغ
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [ZarColors.paperLight, ZarColors.paperMid],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: ZarColors.woodMid, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.55),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const SimorghEmblem(size: 74),
                            const SizedBox(height: 8),
                            const Text(
                              'زرنگار',
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                color: ZarColors.woodDark,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'دفتر واژه‌های پارسی',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: ZarColors.woodMid.withOpacity(0.9),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: ZarColors.slotTan.withOpacity(0.45),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: ZarColors.paperEdge),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        currentLevel.chapter,
                                        style: const TextStyle(
                                          color: ZarColors.ink,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        'مرحله ${toPersianDigits(progress.unlockedStage)} از ${toPersianDigits(kZarLevels.length)}',
                                        style: const TextStyle(
                                          color: ZarColors.woodDark,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: progress.unlockedStage / kZarLevels.length,
                                      minHeight: 8,
                                      backgroundColor: ZarColors.woodDark.withOpacity(0.22),
                                      valueColor: const AlwaysStoppedAnimation<Color>(
                                        ZarColors.leafGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // دکمه اصلی چوبی-طلایی شروع بازی
                      BronzeActionButton(
                        label: isFirstTime
                            ? 'شروع مرحله اول (تمرینی)'
                            : 'ادامه مرحله ${toPersianDigits(progress.unlockedStage)}',
                        icon: Icons.play_arrow_rounded,
                        isPrimary: true,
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

                      // ۳ دکمه برنزی پایین: گردونه روزانه، مراحل بازی، ویدیوی +۳۰ اشرفی
                      Row(
                        children: [
                          Expanded(
                            child: _HomeBronzeTile(
                              icon: Icons.casino_rounded,
                              label: 'گردونه شانس',
                              highlightDot: progress.canSpinDailyWheel,
                              onTap: () {
                                SoundManager.instance.playClick();
                                showDailyWheelDialog(context, progress);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _HomeBronzeTile(
                              icon: Icons.menu_book_rounded,
                              label: 'مراحل بازی',
                              onTap: () {
                                SoundManager.instance.playClick();
                                _showLevelsSheet(context);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _HomeBronzeTile(
                              icon: Icons.ondemand_video_rounded,
                              label: '+۳۰ اشرفی',
                              onTap: () {
                                SoundManager.instance.playClick();
                                showRewardedVideoDialog(context, progress);
                              },
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ],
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

  void _showLevelsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ZarColors.paperLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const Text(
                'فهرست ۱۰۰ مرحله زرنگار',
                style: TextStyle(
                  color: ZarColors.ink,
                  fontSize: 17,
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
                      borderRadius: BorderRadius.circular(12),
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
                                  ? ZarColors.woodMid
                                  : ZarColors.slotTan.withOpacity(0.65),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCurrent ? ZarColors.woodDark : ZarColors.woodLight,
                            width: isCurrent ? 2 : 1.2,
                          ),
                        ),
                        child: Center(
                          child: unlocked
                              ? Text(
                                  toPersianDigits(stageNum),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: isCurrent ? ZarColors.ink : ZarColors.cardCream,
                                  ),
                                )
                              : Icon(
                                  Icons.lock_rounded,
                                  size: 17,
                                  color: ZarColors.woodDark.withOpacity(0.45),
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
// دیالوگ تنظیمات (قطع و وصل صدا، موزیک، مرور آموزش و بازارچه)
// ============================================================
void showSettingsDialog(
  BuildContext context,
  GameProgress progress, {
  VoidCallback? onReplayTutorial,
  bool showHomeButton = false,
}) {
  showDialog(
    context: context,
    builder: (ctx) {
      return AnimatedBuilder(
        animation: SoundManager.instance,
        builder: (context, _) {
          final sm = SoundManager.instance;
          return AlertDialog(
            backgroundColor: ZarColors.paperLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: ZarColors.woodMid, width: 2.5),
            ),
            title: const Row(
              children: [
                Icon(Icons.settings_rounded, color: ZarColors.woodDark),
                SizedBox(width: 8),
                Text(
                  'تنظیمات زرنگار',
                  style: TextStyle(color: ZarColors.ink, fontWeight: FontWeight.w900),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: ZarColors.leafGreen,
                  title: const Text(
                    'افکت‌های صوتی',
                    style: TextStyle(color: ZarColors.ink, fontWeight: FontWeight.w800),
                  ),
                  secondary: Icon(
                    sm.sfxEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                    color: ZarColors.woodDark,
                  ),
                  value: sm.sfxEnabled,
                  onChanged: (_) => sm.toggleSfx(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: ZarColors.leafGreen,
                  title: const Text(
                    'موزیک پس‌زمینه',
                    style: TextStyle(color: ZarColors.ink, fontWeight: FontWeight.w800),
                  ),
                  secondary: Icon(
                    sm.musicEnabled ? Icons.music_note_rounded : Icons.music_off_rounded,
                    color: ZarColors.woodDark,
                  ),
                  value: sm.musicEnabled,
                  onChanged: (_) => sm.toggleMusic(),
                ),
                const Divider(color: ZarColors.paperEdge),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.school_rounded, color: ZarColors.woodDark),
                  title: const Text(
                    'مرور آموزش مرحله اول',
                    style: TextStyle(color: ZarColors.ink, fontWeight: FontWeight.w700),
                  ),
                  onTap: () {
                    SoundManager.instance.playClick();
                    Navigator.pop(ctx);
                    if (onReplayTutorial != null) {
                      onReplayTutorial();
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => GameScreen(
                            progress: progress,
                            initialStageNumber: 1,
                            startTutorial: true,
                          ),
                        ),
                      );
                    }
                  },
                ),
                if (showHomeButton)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.home_rounded, color: ZarColors.woodDark),
                    title: const Text(
                      'بازگشت به صفحه اصلی',
                      style: TextStyle(color: ZarColors.ink, fontWeight: FontWeight.w700),
                    ),
                    onTap: () {
                      SoundManager.instance.playClick();
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ZarColors.woodMid,
                  foregroundColor: ZarColors.cardCream,
                ),
                onPressed: () {
                  SoundManager.instance.playClick();
                  Navigator.pop(ctx);
                },
                child: const Text('بستن', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          );
        },
      );
    },
  );
}

// ============================================================
// گردونه شانس روزانه (۲۰ تا ۱۰۰ اشرفی + پوچ + تیک‌تیک صوتی)
// ============================================================
Future<void> showDailyWheelDialog(
  BuildContext context,
  GameProgress progress,
) async {
  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => _DailyWheelDialog(progress: progress),
  );
}

class _DailyWheelDialog extends StatefulWidget {
  final GameProgress progress;

  const _DailyWheelDialog({required this.progress});

  @override
  State<_DailyWheelDialog> createState() => _DailyWheelDialogState();
}

class _DailyWheelDialogState extends State<_DailyWheelDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _spinController;
  Animation<double>? _spinAnim;
  double _currentAngle = 0.0;
  int _lastTickIndex = 0;
  bool _isSpinning = false;
  String? _resultMessage;
  bool _wonPrize = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  int _pickWeightedSliceIndex() {
    final total = kWheelSlices.fold<int>(0, (sum, s) => sum + s.weight);
    var r = Random().nextInt(total);
    for (int i = 0; i < kWheelSlices.length; i++) {
      r -= kWheelSlices[i].weight;
      if (r < 0) return i;
    }
    return 0;
  }

  Future<void> _startSpin({required bool freeDaily}) async {
    if (_isSpinning) return;
    SoundManager.instance.playClick();

    final targetIndex = _pickWeightedSliceIndex();
    final sliceAngle = (2 * pi) / kWheelSlices.length;
    final desiredMod = (2 * pi - targetIndex * sliceAngle) % (2 * pi);
    final currentMod = _currentAngle % (2 * pi);
    final delta = (desiredMod - currentMod + 2 * pi) % (2 * pi);
    final jitter = (Random().nextDouble() - 0.5) * sliceAngle * 0.42;
    final endAngle = _currentAngle + (6 * 2 * pi) + delta + jitter;

    _lastTickIndex = (_currentAngle / sliceAngle).floor();

    setState(() {
      _isSpinning = true;
      _resultMessage = null;
    });

    _spinController.reset();
    _spinAnim = Tween<double>(begin: _currentAngle, end: endAngle).animate(
      CurvedAnimation(parent: _spinController, curve: Curves.easeOutQuart),
    )..addListener(() {
        final angle = _spinAnim!.value;
        final tickIdx = ((angle + sliceAngle / 2) / sliceAngle).floor();
        if (tickIdx != _lastTickIndex) {
          _lastTickIndex = tickIdx;
          SoundManager.instance.playTick();
          HapticFeedback.selectionClick();
        }
        if (mounted) {
          setState(() => _currentAngle = angle);
        }
      });

    await _spinController.forward();
    final slice = kWheelSlices[targetIndex];
    await widget.progress.finishWheelSpin(slice.reward, usedFreeDaily: freeDaily);

    if (slice.reward > 0) {
      SoundManager.instance.playCoin();
      HapticFeedback.mediumImpact();
    } else {
      SoundManager.instance.playPooch();
      HapticFeedback.lightImpact();
    }

    if (mounted) {
      setState(() {
        _isSpinning = false;
        _wonPrize = slice.reward > 0;
        _resultMessage = slice.reward > 0
            ? 'آفرین! ${toPersianDigits(slice.reward)} اشرفی برنده شدی!'
            : 'این بار پوچ افتاد! فردا یا با ویدیو دوباره امتحان کن.';
      });
    }
  }

  Future<void> _spinWithVideo() async {
    if (_isSpinning) return;
    SoundManager.instance.playClick();
    final watched = await showAdForExtraSpin(context);
    if (watched && mounted) {
      await _startSpin(freeDaily: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canFree = widget.progress.canSpinDailyWheel;

    return Dialog(
      backgroundColor: ZarColors.paperLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: ZarColors.woodMid, width: 3),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.casino_rounded, color: ZarColors.woodDark),
                    SizedBox(width: 6),
                    Text(
                      'گردونه شانس روزانه',
                      style: TextStyle(
                        color: ZarColors.ink,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.close_rounded, color: ZarColors.woodDark),
                  onPressed: _isSpinning
                      ? null
                      : () {
                          SoundManager.instance.playClick();
                          Navigator.pop(context);
                        },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'شانست رو امتحان کن: از ۲۰ تا ۱۰۰ اشرفی (همراه با پوچ)',
              style: TextStyle(
                color: ZarColors.ink.withOpacity(0.75),
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Stack(
              alignment: Alignment.topCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: SizedBox(
                    width: 238,
                    height: 238,
                    child: Transform.rotate(
                      angle: _currentAngle,
                      child: CustomPaint(painter: _SpinWheelPainter()),
                    ),
                  ),
                ),
                CustomPaint(
                  size: const Size(26, 28),
                  painter: _WheelPointerPainter(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_resultMessage != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _wonPrize
                      ? ZarColors.leafGreen.withOpacity(0.18)
                      : ZarColors.alertRed.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _wonPrize ? ZarColors.leafGreenDark : ZarColors.alertRed,
                  ),
                ),
                child: Text(
                  _resultMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ZarColors.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            if (canFree)
              BronzeActionButton(
                label: _isSpinning ? 'در حال چرخش...' : 'چرخاندن رایگان امروز',
                icon: Icons.refresh_rounded,
                isPrimary: true,
                height: 48,
                onTap: _isSpinning ? () {} : () => _startSpin(freeDaily: true),
              )
            else
              BronzeActionButton(
                label: _isSpinning ? 'در حال چرخش...' : 'چرخش اضافه با تماشای ویدیو',
                icon: Icons.ondemand_video_rounded,
                isPrimary: false,
                height: 48,
                onTap: _isSpinning ? () {} : _spinWithVideo,
              ),
          ],
        ),
      ),
    );
  }
}

class _SpinWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final sliceAngle = (2 * pi) / kWheelSlices.length;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(center, radius + 5, Paint()..color = ZarColors.woodDark);
    canvas.drawCircle(center, radius + 2, Paint()..color = ZarColors.bronzeLight);

    for (int i = 0; i < kWheelSlices.length; i++) {
      final slice = kWheelSlices[i];
      final startAngle = -pi / 2 + i * sliceAngle - sliceAngle / 2;

      canvas.drawArc(rect, startAngle, sliceAngle, true, Paint()..color = slice.color);
      canvas.drawArc(
        rect,
        startAngle,
        sliceAngle,
        true,
        Paint()
          ..color = ZarColors.cardCream.withOpacity(0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      final midAngle = startAngle + sliceAngle / 2;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(midAngle + pi / 2);

      final tp = TextPainter(
        text: TextSpan(
          text: slice.label,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            color: slice.reward == 100 ? ZarColors.ink : ZarColors.cardCream,
            fontSize: slice.reward == 0 ? 14.5 : 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -radius * 0.72 - tp.height / 2));

      if (slice.reward > 0) {
        final subTp = TextPainter(
          text: TextSpan(
            text: 'اشرفی',
            style: TextStyle(
              fontFamily: 'Vazirmatn',
              color: (slice.reward == 100 ? ZarColors.ink : ZarColors.goldBright)
                  .withOpacity(0.92),
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.rtl,
        )..layout();
        subTp.paint(canvas, Offset(-subTp.width / 2, -radius * 0.49 - subTp.height / 2));
      }
      canvas.restore();
    }

    for (int i = 0; i < kWheelSlices.length; i++) {
      final a = -pi / 2 + i * sliceAngle - sliceAngle / 2;
      final peg = Offset(center.dx + (radius - 2) * cos(a), center.dy + (radius - 2) * sin(a));
      canvas.drawCircle(peg, 3, Paint()..color = ZarColors.cardCream);
    }

    canvas.drawCircle(center, 21, Paint()..color = ZarColors.woodDark);
    canvas.drawCircle(center, 17, Paint()..color = ZarColors.gold);
    canvas.drawCircle(center, 7, Paint()..color = ZarColors.cardCream);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WheelPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 4)
      ..quadraticBezierTo(size.width / 2, -2, size.width, 4)
      ..close();
    canvas.drawPath(path, Paint()..color = ZarColors.alertRed);
    canvas.drawPath(
      path,
      Paint()
        ..color = ZarColors.woodDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Future<bool> showAdForExtraSpin(BuildContext context) async {
  int secondsLeft = 3;
  Timer? timer;
  bool completed = false;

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
            backgroundColor: ZarColors.paperLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: ZarColors.woodMid, width: 2),
            ),
            title: const Row(
              children: [
                Icon(Icons.ondemand_video_rounded, color: ZarColors.woodDark),
                SizedBox(width: 8),
                Text(
                  'ویدیوی چرخش اضافه',
                  style: TextStyle(color: ZarColors.ink, fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ],
            ),
            content: Text(
              secondsLeft > 0
                  ? 'صبر کن: ${toPersianDigits(secondsLeft)} ثانیه تا باز شدن چرخش اضافه...'
                  : 'چرخش اضافه گردونه آماده است!',
              style: const TextStyle(color: ZarColors.ink, fontWeight: FontWeight.w700),
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: secondsLeft == 0 ? ZarColors.gold : Colors.grey.shade400,
                  foregroundColor: ZarColors.ink,
                ),
                onPressed: secondsLeft == 0
                    ? () {
                        completed = true;
                        Navigator.pop(ctx);
                      }
                    : null,
                child: const Text('شروع چرخش', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          );
        },
      );
    },
  );
  timer?.cancel();
  return completed;
}

// ============================================================
// آموزش تعاملی مرحله اول
// ============================================================
enum _TutorialStep {
  none,
  intro,
  swipeFirstWord,
  explainHints,
  swipeSecondWord,
}

// ============================================================
// صفحه اصلی بازی (دفتر باز کاهی + تخته چوب گردویی + کارت‌های حروف)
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

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late int _stageNumber;
  late ZarLevel _level;
  late List<String> _wheelLetters;
  late List<double> _cardTilts;
  final Map<int, Set<int>> _revealedCells = {};
  final Set<String> _foundExtraWords = {};

  List<int> _selectedIndices = [];
  Offset? _dragPosition;
  bool _magnifierMode = false;
  bool _stageCompleted = false;

  _TutorialStep _tutorialStep = _TutorialStep.none;
  late AnimationController _guideAnimController;
  double _shuffleTurns = 0.0;

  String _tipMessage = '';
  Color _tipColor = ZarColors.goldBright;
  Timer? _tipResetTimer;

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
    _tipResetTimer?.cancel();
    _guideAnimController.dispose();
    super.dispose();
  }

  void _generateCardTilts() {
    const preset = [0.02, -0.07, 0.08, -0.05, 0.06, -0.04, 0.05];
    _cardTilts = List.generate(
      _wheelLetters.length,
      (i) => preset[i % preset.length],
    );
  }

  void _loadStage(int stageNum, {bool withTutorial = false}) {
    _tipResetTimer?.cancel();
    _stageNumber = stageNum.clamp(1, kZarLevels.length);
    _level = kZarLevels[_stageNumber - 1];
    _wheelLetters = List<String>.from(_level.letters);
    _generateCardTilts();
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
      _tipColor = ZarColors.goldBright;
      _tipMessage =
          'خوش اومدی! مرحله اول رو تمرینی با هم می‌ریم تا روش وصل کردن کارت‌ها و ابزارها رو سریع یاد بگیری.';
    } else {
      _tutorialStep = _TutorialStep.none;
      _tipMessage = '';
    }
  }

  void _showTip(String msg, Color color, {bool persist = false}) {
    _tipResetTimer?.cancel();
    setState(() {
      _tipMessage = msg;
      _tipColor = color;
    });
    if (!persist && _tutorialStep == _TutorialStep.none) {
      _tipResetTimer = Timer(const Duration(milliseconds: 2100), () {
        if (mounted && _tutorialStep == _TutorialStep.none) {
          setState(() => _tipMessage = '');
        }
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

  int get _bonusWordIndex => _level.words.length >= 3 ? _level.words.length - 1 : -1;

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
      _tipMessage =
          'انگشتت رو روی کارت‌های چوبی بکش و ${_formatWordSteps(firstWord)} رو وصل کن تا «$firstWord» نوشته بشه.';
    });
  }

  void _advanceTutorialFromHints() {
    SoundManager.instance.playClick();
    final secondWord = _nextUnsolvedWord();
    if (secondWord == null) {
      setState(() {
        _tutorialStep = _TutorialStep.none;
        _tipMessage = '';
      });
      return;
    }
    setState(() {
      _tutorialStep = _TutorialStep.swipeSecondWord;
      _tipMessage =
          'حالا طبق خط راهنما ${_formatWordSteps(secondWord)} رو وصل کن تا مرحله تمرینی کامل شه.';
    });
  }

  void _shuffleBoard() {
    HapticFeedback.selectionClick();
    SoundManager.instance.playShuffle();
    setState(() {
      _shuffleTurns += 0.5;
      if (_wheelLetters.length > 1) {
        final prev = List<String>.from(_wheelLetters);
        for (int tries = 0; tries < 5; tries++) {
          _wheelLetters.shuffle(Random());
          if (_wheelLetters.join() != prev.join()) break;
        }
        _cardTilts.shuffle(Random());
      }
    });
  }

  String get _currentFormedWord =>
      _selectedIndices.map((i) => _wheelLetters[i]).join();

  List<Offset> _cardOffsets(int count, double boardWidth, double boardHeight) {
    final cx = boardWidth / 2;
    final cy = boardHeight / 2;
    final rx = boardWidth * 0.31;
    final ry = boardHeight * 0.31;
    return List.generate(count, (i) {
      final angle = -pi / 2 + (2 * pi * i / count);
      return Offset(cx + rx * cos(angle), cy + ry * sin(angle));
    });
  }

  void _handleBoardTouch(Offset localPos, double boardW, double boardH) {
    if (_stageCompleted) return;
    if (_tutorialStep == _TutorialStep.intro ||
        _tutorialStep == _TutorialStep.explainHints) {
      return;
    }

    final offsets = _cardOffsets(_wheelLetters.length, boardW, boardH);
    final hitRadius = min(boardW, boardH) * 0.16;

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

  Future<void> _handleBoardRelease() async {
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
        _showTip('واژه «$word» قبلاً در دفتر نوشته شده', ZarColors.goldBright);
        return;
      }
      HapticFeedback.mediumImpact();
      final isBonusWord = matchIndex == _bonusWordIndex;
      setState(() {
        for (int c = 0; c < _level.words[matchIndex].length; c++) {
          _revealedCells[matchIndex]!.add(c);
        }
      });

      if (isBonusWord) {
        await widget.progress.addAshrafi(GameProgress.bonusWordReward);
      } else {
        SoundManager.instance.playWordOk();
      }

      if (_allWordsSolved()) {
        await _onStageComplete();
        return;
      }

      if (_tutorialStep == _TutorialStep.swipeFirstWord) {
        setState(() {
          _tutorialStep = _TutorialStep.explainHints;
          _tipMessage =
              'آفرین! هر وقت گیر کردی از دکمه چرخش پایین راست برای جابه‌جایی کارت‌ها یا از دکمه لامپ پایین چپ کمک بگیر (زیر ۴۰ اشرفی راهنما قفل میشه).';
        });
      } else if (isBonusWord) {
        _showTip('واژه طلایی! +۵ اشرفی اضافه گرفتی', ZarColors.goldBright);
      } else {
        _showTip('آفرین! «$word» پیدا شد', ZarColors.leafGreen);
      }
      return;
    }

    if (_level.extraWords.contains(word)) {
      if (_foundExtraWords.contains(word)) {
        SoundManager.instance.playClick();
        _showTip('این واژه اضافه قبلاً ثبت شده', ZarColors.goldBright);
      } else {
        HapticFeedback.lightImpact();
        _foundExtraWords.add(word);
        final earnedChest = await widget.progress.recordExtraWord();
        if (earnedChest) {
          SoundManager.instance.playCoin();
          _showTip('صندوق واژه‌های اضافه پر شد! +۲۵ اشرفی', ZarColors.goldBright);
        } else {
          SoundManager.instance.playExtraWord();
          _showTip(
            'واژه اضافه! (${toPersianDigits(widget.progress.extraWordsProgress)} از ۵)',
            ZarColors.goldBright,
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
      _showTip(
        'طبق مسیر راهنما ${_formatWordSteps(target)} رو به هم وصل کن.',
        ZarColors.alertRed,
        persist: true,
      );
    } else {
      _showTip('«$word» در این صفحه نیست', ZarColors.alertRed);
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
      _tipMessage = '';
    });

    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final isLastStage = _stageNumber >= kZarLevels.length;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: ZarColors.paperLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: ZarColors.woodMid, width: 3),
          ),
          title: Column(
            children: [
              const SimorghEmblem(size: 64),
              const SizedBox(height: 8),
              Text(
                wasTutorial
                    ? 'تمرین با موفقیت تمام شد!'
                    : isLastStage
                        ? 'هر ۱۰۰ مرحله زرنگار کامل شد!'
                        : 'مرحله ${toPersianDigits(_stageNumber)} تکمیل شد',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: ZarColors.ink,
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: ZarColors.slotTan.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: ZarColors.gold, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on_rounded, color: ZarColors.goldDark),
                    const SizedBox(width: 6),
                    Text(
                      '+${toPersianDigits(earned)} اشرفی پاداش',
                      style: const TextStyle(
                        color: ZarColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ZarColors.woodDark,
                    side: const BorderSide(color: ZarColors.woodMid, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            BronzeActionButton(
              label: isLastStage ? 'بازگشت به خانه' : 'مرحله بعدی',
              icon: Icons.arrow_forward_rounded,
              isPrimary: true,
              height: 48,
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
        backgroundColor: ZarColors.paperLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: ZarColors.woodMid, width: 2),
        ),
        title: const Text(
          'جایگاه تبلیغ بین‌مرحله‌ای تپسل',
          style: TextStyle(color: ZarColors.ink, fontWeight: FontWeight.w900, fontSize: 16),
        ),
        content: const Text(
          'این تبلیغ هر ۳ مرحله یک‌بار نمایش داده می‌شود و با خرید بسته «حذف تبلیغات» برای همیشه برداشته می‌شود.',
          style: TextStyle(color: ZarColors.ink),
        ),
        actions: [
          TextButton(
            onPressed: () {
              SoundManager.instance.playClick();
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => StoreScreen(progress: widget.progress)),
              );
            },
            child: const Text('حذف تبلیغات', style: TextStyle(color: ZarColors.woodDark, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ZarColors.gold,
              foregroundColor: ZarColors.ink,
            ),
            onPressed: () {
              SoundManager.instance.playClick();
              Navigator.pop(ctx);
            },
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
      backgroundColor: ZarColors.paperLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_rounded, color: ZarColors.woodDark, size: 38),
              const SizedBox(height: 8),
              const Text(
                'اشرفی کافی نیست',
                style: TextStyle(
                  color: ZarColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'برای «$hintName» به ${toPersianDigits(shortage)} اشرفی دیگر نیاز داری.\nاز گردونه شانس، تماشای ویدیو یا بازارچه اشرفی بگیر.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: ZarColors.ink, height: 1.55),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ZarColors.woodDark,
                        side: const BorderSide(color: ZarColors.woodMid, width: 1.6),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        SoundManager.instance.playClick();
                        Navigator.pop(ctx);
                        showRewardedVideoDialog(context, widget.progress);
                      },
                      icon: const Icon(Icons.ondemand_video_rounded),
                      label: const Text('+۳۰ رایگان', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ZarColors.gold,
                        foregroundColor: ZarColors.ink,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        SoundManager.instance.playClick();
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
      _showTip('در مرحله تمرینی مسیر روشن را بکش', ZarColors.goldBright, persist: true);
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
    SoundManager.instance.playHint();
    setState(() {
      _magnifierMode = false;
      _revealedCells[pick.key]!.add(pick.value);
    });
    _showTip('یک حرف آشکار شد', ZarColors.goldBright);
    if (_allWordsSolved()) await _onStageComplete();
  }

  void _toggleMagnifierHint() {
    if (_tutorialStep != _TutorialStep.none) {
      SoundManager.instance.playClick();
      _showTip('در مرحله تمرینی اشرفیت را نگه دار', ZarColors.goldBright, persist: true);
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
    _showTip('روی هر خانه خالی در دفتر بزن تا باز شود', ZarColors.leafGreen, persist: true);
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
    SoundManager.instance.playHint();
    setState(() {
      _magnifierMode = false;
      _revealedCells[wordIdx]!.add(charIdx);
    });
    _showTip('خانه انتخابی باز شد', ZarColors.leafGreen);
    if (_allWordsSolved()) await _onStageComplete();
  }

  Future<void> _useBombHint() async {
    if (_tutorialStep != _TutorialStep.none) {
      SoundManager.instance.playClick();
      _showTip('بمب را برای مراحل سخت‌تر نگه دار', ZarColors.goldBright, persist: true);
      return;
    }
    if (widget.progress.ashrafi < GameProgress.costBomb) {
      _showInsufficientAshrafiSheet(GameProgress.costBomb, 'بمب ۳تایی');
      return;
    }
    final hidden = _getAllHiddenCells();
    if (hidden.isEmpty) return;
    await widget.progress.spendAshrafi(GameProgress.costBomb);
    hidden.shuffle(Random());
    final count = min(3, hidden.length);
    HapticFeedback.heavyImpact();
    SoundManager.instance.playMagic();
    setState(() {
      _magnifierMode = false;
      for (int i = 0; i < count; i++) {
        _revealedCells[hidden[i].key]!.add(hidden[i].value);
      }
    });
    _showTip('${toPersianDigits(count)} حرف هم‌زمان باز شد', ZarColors.goldBright);
    if (_allWordsSolved()) await _onStageComplete();
  }

  Future<void> _useGoldenKeyHint() async {
    if (_tutorialStep != _TutorialStep.none) {
      SoundManager.instance.playClick();
      _showTip('کلید طلایی را برای مراحل سخت‌تر نگه دار', ZarColors.goldBright, persist: true);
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
    SoundManager.instance.playMagic();
    setState(() {
      _magnifierMode = false;
      for (int c = 0; c < _level.words[wIdx].length; c++) {
        _revealedCells[wIdx]!.add(c);
      }
    });
    _showTip('کل واژه «${_level.words[wIdx]}» باز شد', ZarColors.goldBright);
    if (_allWordsSolved()) await _onStageComplete();
  }

  // ساخت ردیف یک کلمه داخل صفحه دفتر کاهی
  Widget _buildWordRow(int wIdx, double tileSize) {
    final word = _level.words[wIdx];
    final isBonus = wIdx == _bonusWordIndex;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(word.length, (cIdx) {
          final isShown = _revealedCells[wIdx]?.contains(cIdx) ?? false;
          return GestureDetector(
            onTap: () => _onTileTapped(wIdx, cIdx),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: tileSize,
              height: tileSize,
              margin: const EdgeInsets.symmetric(horizontal: 2.2),
              decoration: BoxDecoration(
                color: isShown ? ZarColors.slotSolved : ZarColors.slotTan,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: _magnifierMode && !isShown
                      ? ZarColors.leafGreen
                      : isShown
                          ? ZarColors.woodLight.withOpacity(0.55)
                          : ZarColors.paperEdge,
                  width: _magnifierMode && !isShown ? 2.2 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: ZarColors.woodDark.withOpacity(isShown ? 0.22 : 0.12),
                    offset: const Offset(0, 1.5),
                    blurRadius: 1,
                  ),
                ],
              ),
              child: Center(
                child: isShown
                    ? Text(
                        word[cIdx],
                        style: TextStyle(
                          color: ZarColors.ink,
                          fontSize: (tileSize * 0.54).clamp(15.0, 22.0),
                          fontWeight: FontWeight.w900,
                        ),
                      )
                    : isBonus
                        ? Container(
                            width: tileSize * 0.62,
                            height: tileSize * 0.62,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [ZarColors.goldBright, ZarColors.gold],
                              ),
                              border: Border.all(color: ZarColors.goldDark, width: 1.2),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.star_rounded,
                                size: tileSize * 0.34,
                                color: ZarColors.woodDark,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
              ),
            ),
          );
        }),
      ),
    );
  }

  // چیدمان هوشمند دوصفحه‌ای داخل دفتر باز (دقیقاً سبک فندق بدون سرریز)
  Widget _buildOpenBookWords(double maxBookWidth) {
    final longIndices = <int>[];
    final regularIndices = <int>[];
    for (int i = 0; i < _level.words.length; i++) {
      if (_level.words[i].length >= 6) {
        longIndices.add(i);
      } else {
        regularIndices.add(i);
      }
    }

    final rightCol = <int>[];
    final leftCol = <int>[];
    for (int i = 0; i < regularIndices.length; i++) {
      if (i.isEven) {
        rightCol.add(regularIndices[i]);
      } else {
        leftCol.add(regularIndices[i]);
      }
    }

    final halfWidth = (maxBookWidth - 26) / 2;
    int maxColLen = 3;
    for (final idx in regularIndices) {
      if (_level.words[idx].length > maxColLen) {
        maxColLen = _level.words[idx].length;
      }
    }
    final colTileSize = ((halfWidth / maxColLen) - 5.5).clamp(26.0, 38.0);
    final longTileSize = ((maxBookWidth - 34) / 6 - 5).clamp(29.0, 40.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // اگر کلمه ۶ حرفی داشت، تمیز بالای دفتر نمایش داده می‌شود تا ریز نشود
        for (final idx in longIndices) _buildWordRow(idx, longTileSize),
        if (longIndices.isNotEmpty && regularIndices.isNotEmpty)
          const SizedBox(height: 6),
        if (regularIndices.isNotEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // صفحه سمت راست دفتر
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: rightCol.map((i) => _buildWordRow(i, colTileSize)).toList(),
                ),
              ),
              const SizedBox(width: 14),
              // صفحه سمت چپ دفتر
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: leftCol.map((i) => _buildWordRow(i, colTileSize)).toList(),
                ),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.progress,
      builder: (context, _) {
        final mq = MediaQuery.of(context);
        final screenW = mq.size.width;
        final chapterStep = ((_stageNumber - 1) % 20) + 1;
        final boardW = (screenW * 0.70).clamp(235.0, 295.0);
        final boardH = (boardW * 0.88).clamp(208.0, 256.0);
        final highlightHints = _tutorialStep == _TutorialStep.explainHints;

        return Scaffold(
          body: PersianDeskBackground(
            child: SafeArea(
              child: Column(
                children: [
                  // ۱. نوار چوبی بالایی (تنظیمات + مرحله + پیشرفت دفتر + اشرفی با + سبز)
                  _WoodenTopBar(
                    ashrafi: widget.progress.ashrafi,
                    stageNumber: _stageNumber,
                    chapterStep: chapterStep,
                    onAddCoins: () {
                      SoundManager.instance.playClick();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StoreScreen(progress: widget.progress),
                        ),
                      );
                    },
                    onSettingsTap: () {
                      SoundManager.instance.playClick();
                      showSettingsDialog(
                        context,
                        widget.progress,
                        showHomeButton: true,
                        onReplayTutorial: () {
                          setState(() => _loadStage(1, withTutorial: true));
                        },
                      );
                    },
                  ),

                  // ۲. دفتر باز کاهی (محل قرارگیری جدول کلمات)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return _OpenAntiqueBook(
                            extraProgress: widget.progress.extraWordsProgress,
                            child: Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                child: _buildOpenBookWords(constraints.maxWidth - 20),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // کادر آموزش مرحله اول (فقط در حالت تمرینی)
                  if (_tutorialStep != _TutorialStep.none)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
                      child: _ParchmentGuideBanner(
                        message: _tipMessage,
                        actionLabel: _tutorialStep == _TutorialStep.intro
                            ? 'شروع تمرین'
                            : _tutorialStep == _TutorialStep.explainHints
                                ? 'فهمیدم، ادامه'
                                : null,
                        onActionTap: _tutorialStep == _TutorialStep.intro
                            ? _advanceTutorialFromIntro
                            : _tutorialStep == _TutorialStep.explainHints
                                ? _advanceTutorialFromHints
                                : null,
                      ),
                    ),

                  // نوار میانی بالای تخته چوبی: کلمه در حال کشیدن + دکمه‌های کوچک گردونه و ویدیو
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _MiniWoodenBadgeButton(
                          icon: Icons.casino_rounded,
                          label: 'گردونه',
                          showDot: widget.progress.canSpinDailyWheel,
                          onTap: () {
                            SoundManager.instance.playClick();
                            showDailyWheelDialog(context, widget.progress);
                          },
                        ),
                        Expanded(
                          child: Center(
                            child: _selectedIndices.isNotEmpty
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ZarColors.cardCream,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: ZarColors.woodLight,
                                        width: 1.8,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black45,
                                          blurRadius: 6,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      _currentFormedWord,
                                      style: const TextStyle(
                                        color: ZarColors.ink,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  )
                                : (_tutorialStep == _TutorialStep.none &&
                                        _tipMessage.isNotEmpty)
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: ZarColors.woodFrame.withOpacity(0.9),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: _tipColor.withOpacity(0.75),
                                          ),
                                        ),
                                        child: Text(
                                          _tipMessage,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: _tipColor,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      )
                                    : const SizedBox(height: 30),
                          ),
                        ),
                        _MiniWoodenBadgeButton(
                          icon: Icons.ondemand_video_rounded,
                          label: '+۳۰ رایگان',
                          onTap: () {
                            SoundManager.instance.playClick();
                            showRewardedVideoDialog(context, widget.progress);
                          },
                        ),
                      ],
                    ),
                  ),

                  // ۳. تخته چوب گردویی و کارت‌های مربعی حروف
                  SizedBox(
                    width: boardW,
                    height: boardH,
                    child: GestureDetector(
                      onPanStart: (d) =>
                          _handleBoardTouch(d.localPosition, boardW, boardH),
                      onPanUpdate: (d) =>
                          _handleBoardTouch(d.localPosition, boardW, boardH),
                      onPanEnd: (_) => _handleBoardRelease(),
                      child: AnimatedBuilder(
                        animation: _guideAnimController,
                        builder: (context, _) {
                          final offsets =
                              _cardOffsets(_wheelLetters.length, boardW, boardH);
                          final guideIndices = _activeTutorialIndices;
                          final cardSize =
                              (min(boardW, boardH) * 0.235).clamp(48.0, 58.0);
                          return Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _WalnutBoardPainter(
                                    offsets: offsets,
                                    selectedIndices: _selectedIndices,
                                    dragPosition: _dragPosition,
                                    tutorialPathIndices: guideIndices,
                                    tutorialProgress: _guideAnimController.value,
                                  ),
                                ),
                              ),
                              ...List.generate(_wheelLetters.length, (i) {
                                final selected = _selectedIndices.contains(i);
                                final isFirstGuide = guideIndices.isNotEmpty &&
                                    guideIndices.first == i &&
                                    !selected;
                                return Positioned(
                                  left: offsets[i].dx - cardSize / 2,
                                  top: offsets[i].dy - cardSize / 2,
                                  child: Transform.rotate(
                                    angle: selected ? 0.0 : _cardTilts[i],
                                    child: AnimatedScale(
                                      scale: selected ? 1.09 : 1.0,
                                      duration: const Duration(milliseconds: 110),
                                      child: Container(
                                        width: cardSize,
                                        height: cardSize,
                                        decoration: BoxDecoration(
                                          gradient: selected
                                              ? const LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [
                                                    ZarColors.goldBright,
                                                    ZarColors.gold,
                                                  ],
                                                )
                                              : const LinearGradient(
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                  colors: [
                                                    ZarColors.cardCream,
                                                    ZarColors.paperMid,
                                                  ],
                                                ),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(
                                            color: selected
                                                ? ZarColors.woodDark
                                                : isFirstGuide
                                                    ? ZarColors.alertRed
                                                    : ZarColors.cardBorder,
                                            width: selected || isFirstGuide ? 2.4 : 1.6,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                selected ? 0.55 : 0.42,
                                              ),
                                              blurRadius: selected ? 8 : 5,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(
                                            _wheelLetters[i],
                                            style: const TextStyle(
                                              color: ZarColors.ink,
                                              fontSize: 26,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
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

                  const SizedBox(height: 8),

                  // ۴. نوار برنزی پایین (راست: دکمه بزرگ چرخش | وسط: ۳ راهنمای دیگر | چپ: دکمه بزرگ لامپ)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: highlightHints
                          ? ZarColors.gold.withOpacity(0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      border: highlightHints
                          ? Border.all(color: ZarColors.goldBright, width: 2)
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // دکمه بزرگ چرخش حروف (پایین راست)
                        _CornerBronzeButton(
                          icon: Icons.autorenew_rounded,
                          subLabel: 'چرخش',
                          turns: _shuffleTurns,
                          onTap: _shuffleBoard,
                        ),

                        // سه ابزار راهنمای تکمیلی در وسط
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CompactHintTile(
                              icon: Icons.search_rounded,
                              cost: GameProgress.costMagnifier,
                              canAfford:
                                  widget.progress.ashrafi >= GameProgress.costMagnifier,
                              active: _magnifierMode,
                              onTap: _toggleMagnifierHint,
                            ),
                            const SizedBox(width: 6),
                            _CompactHintTile(
                              icon: Icons.auto_awesome_rounded,
                              cost: GameProgress.costBomb,
                              canAfford:
                                  widget.progress.ashrafi >= GameProgress.costBomb,
                              onTap: _useBombHint,
                            ),
                            const SizedBox(width: 6),
                            _CompactHintTile(
                              icon: Icons.vpn_key_rounded,
                              cost: GameProgress.costGoldenKey,
                              canAfford:
                                  widget.progress.ashrafi >= GameProgress.costGoldenKey,
                              onTap: _useGoldenKeyHint,
                            ),
                          ],
                        ),

                        // دکمه بزرگ لامپ راهنما (پایین چپ - مثل فندق)
                        _CornerBronzeButton(
                          icon: widget.progress.ashrafi >= GameProgress.costBulb
                              ? Icons.lightbulb_outline_rounded
                              : Icons.lock_rounded,
                          subLabel: toPersianDigits(GameProgress.costBulb),
                          dimmed: widget.progress.ashrafi < GameProgress.costBulb,
                          onTap: _useBulbHint,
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

// ============================================================
// نقاش تخته چوب گردویی و خط اتصال کارت‌ها
// ============================================================
class _WalnutBoardPainter extends CustomPainter {
  final List<Offset> offsets;
  final List<int> selectedIndices;
  final Offset? dragPosition;
  final List<int> tutorialPathIndices;
  final double tutorialProgress;

  _WalnutBoardPainter({
    required this.offsets,
    required this.selectedIndices,
    required this.dragPosition,
    required this.tutorialPathIndices,
    required this.tutorialProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));

    // سایه زیر تخته چوبی
    canvas.drawRRect(
      rrect.shift(const Offset(0, 6)),
      Paint()
        ..color = Colors.black.withOpacity(0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // بدنه چوب گردویی تیره با گرادیان گرم
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF5A341B),
            Color(0xFF472713),
            Color(0xFF3A1F0E),
          ],
        ).createShader(rect),
    );

    // بافت ظریف رگه‌های عمودی چوب
    canvas.save();
    canvas.clipRRect(rrect);
    final grainPaint = Paint()
      ..color = Colors.black.withOpacity(0.11)
      ..strokeWidth = 1.4;
    for (double x = 14; x < size.width; x += 22) {
      final path = Path()
        ..moveTo(x, 0)
        ..quadraticBezierTo(x + 4, size.height * 0.5, x - 2, size.height);
      canvas.drawPath(path, grainPaint);
    }
    canvas.restore();

    // قاب چوبی برجسته دور تخته
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = ZarColors.woodFrame
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(3.5), const Radius.circular(8)),
      Paint()
        ..color = ZarColors.woodLight.withOpacity(0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // مسیر راهنمای مرحله اول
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
          ..color = ZarColors.goldBright.withOpacity(0.35)
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );

      final segments = tutorialPathIndices.length - 1;
      final scaled = tutorialProgress * segments;
      final segIdx = scaled.floor().clamp(0, segments - 1);
      final segT = (scaled - segIdx).clamp(0.0, 1.0);
      final dot = Offset.lerp(
        offsets[tutorialPathIndices[segIdx]],
        offsets[tutorialPathIndices[segIdx + 1]],
        segT,
      )!;
      canvas.drawCircle(dot, 13, Paint()..color = ZarColors.gold.withOpacity(0.35));
      canvas.drawCircle(dot, 7, Paint()..color = ZarColors.goldBright);
      canvas.drawCircle(dot, 3, Paint()..color = Colors.white);
    }

    // خط اتصال طلایی هنگام کشیدن انگشت بین کارت‌ها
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
          ..color = Colors.black.withOpacity(0.45)
          ..strokeWidth = 11
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = ZarColors.goldBright
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WalnutBoardPainter oldDelegate) => true;
}

// ============================================================
// ویجت دفتر باز قدیمی (صفحه کاهی + شیار وسط + لبه ورق‌ها)
// ============================================================
class _OpenAntiqueBook extends StatelessWidget {
  final Widget child;
  final int extraProgress;

  const _OpenAntiqueBook({
    required this.child,
    required this.extraProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ZarColors.woodDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ZarColors.woodFrame, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.55),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(5, 4, 5, 7),
      child: Container(
        decoration: BoxDecoration(
          color: ZarColors.paperEdge,
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.only(bottom: 4),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            gradient: const LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [
                ZarColors.paperMid,
                ZarColors.paperLight,
                Color(0xFFD8C29F),
                ZarColors.paperLight,
                ZarColors.paperMid,
              ],
              stops: [0.0, 0.44, 0.50, 0.56, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // سایه ملایم خط تا شدن وسط دفتر
              Center(
                child: Container(
                  width: 12,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        ZarColors.woodDark.withOpacity(0.14),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              child,
              // نشانگر ظریف صندوق کلمات اضافه در پایین دفتر
              Positioned(
                bottom: 5,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: ZarColors.woodDark.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_stories_rounded, size: 12, color: ZarColors.woodMid),
                      const SizedBox(width: 4),
                      Text(
                        'واژه اضافه: ${toPersianDigits(extraProgress)}/۵',
                        style: const TextStyle(
                          color: ZarColors.woodDark,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// نوار چوبی بالایی (دقیقاً با چیدمان فندق)
// ============================================================
class _WoodenTopBar extends StatelessWidget {
  final int ashrafi;
  final int stageNumber;
  final int chapterStep;
  final VoidCallback onAddCoins;
  final VoidCallback onSettingsTap;

  const _WoodenTopBar({
    required this.ashrafi,
    required this.stageNumber,
    required this.chapterStep,
    required this.onAddCoins,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 6, 8, 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ZarColors.woodMid, ZarColors.woodDark],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ZarColors.bronzeMid, width: 1.6),
        boxShadow: const [
          BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // سمت راست: دکمه تنظیمات + شماره مرحله با عدد سبز
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: onSettingsTap,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [ZarColors.bronzeLight, ZarColors.bronzeDark],
                    ),
                    border: Border.all(color: ZarColors.woodFrame, width: 1.6),
                  ),
                  child: const Icon(Icons.settings_rounded, color: ZarColors.cardCream, size: 19),
                ),
              ),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: ZarColors.woodFrame.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ZarColors.bronzeMid.withOpacity(0.6)),
                ),
                child: Column(
                  children: [
                    Text(
                      toPersianDigits(stageNumber),
                      style: const TextStyle(
                        color: ZarColors.leafGreen,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                      ),
                    ),
                    const Text(
                      'مرحله',
                      style: TextStyle(
                        color: ZarColors.cardCream,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // وسط: پیشرفت دفتر (مثلاً ۱۷/۲۰)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${toPersianDigits(chapterStep)}/${toPersianDigits(20)}',
                    style: const TextStyle(
                      color: ZarColors.cardCream,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: chapterStep / 20,
                      minHeight: 6,
                      backgroundColor: ZarColors.woodFrame,
                      valueColor: const AlwaysStoppedAnimation<Color>(ZarColors.paperLight),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // سمت چپ: موجودی اشرفی + دکمه سبز + برای بازارچه
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onAddCoins,
            child: Container(
              padding: const EdgeInsets.fromLTRB(4, 3, 4, 3),
              decoration: BoxDecoration(
                color: ZarColors.woodFrame.withOpacity(0.85),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ZarColors.bronzeMid, width: 1.4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [ZarColors.leafGreen, ZarColors.leafGreenDark],
                      ),
                      border: Border.all(color: ZarColors.cardCream, width: 1.2),
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 17),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: Text(
                      toPersianDigits(ashrafi),
                      style: const TextStyle(
                        color: ZarColors.cardCream,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [ZarColors.goldBright, ZarColors.gold],
                      ),
                      border: Border.all(color: ZarColors.goldDark, width: 1.4),
                    ),
                    child: const Center(
                      child: Text(
                        'زر',
                        style: TextStyle(
                          color: ZarColors.woodDark,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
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
            backgroundColor: ZarColors.woodDark,
            foregroundColor: ZarColors.goldBright,
            title: const Text('بازارچه اشرفی', style: TextStyle(fontWeight: FontWeight.w900)),
            actions: [
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Center(
                  child: Text(
                    '${toPersianDigits(progress.ashrafi)} اشرفی',
                    style: const TextStyle(
                      color: ZarColors.cardCream,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: PersianDeskBackground(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ZarColors.paperLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ZarColors.leafGreenDark, width: 2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.ondemand_video_rounded, color: ZarColors.leafGreenDark, size: 32),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'اشرفی رایگان با تماشای ویدیو',
                              style: TextStyle(
                                color: ZarColors.ink,
                                fontWeight: FontWeight.w900,
                                fontSize: 14.5,
                              ),
                            ),
                            Text(
                              'هر ویدیو = +۳۰ اشرفی هدیه فوری',
                              style: TextStyle(
                                color: ZarColors.leafGreenDark,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ZarColors.leafGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          SoundManager.instance.playClick();
                          showRewardedVideoDialog(context, progress);
                        },
                        child: const Text('دریافت', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
                ...visiblePacks.map((pack) {
                  final highlighted = pack.badge != null;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 11),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ZarColors.paperLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: highlighted ? ZarColors.gold : ZarColors.woodLight,
                        width: highlighted ? 2.4 : 1.4,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ZarColors.slotTan.withOpacity(0.55),
                            border: Border.all(color: ZarColors.gold, width: 1.8),
                          ),
                          child: Icon(
                            pack.ashrafi == 0
                                ? Icons.block_rounded
                                : Icons.monetization_on_rounded,
                            color: ZarColors.goldDark,
                            size: 25,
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
                                        color: ZarColors.ink,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                  ),
                                  if (pack.badge != null) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: ZarColors.alertRed,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        pack.badge!,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              if (pack.ashrafi > 0)
                                Text(
                                  '${toPersianDigits(pack.ashrafi)} اشرفی',
                                  style: const TextStyle(
                                    color: ZarColors.goldDark,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13.5,
                                  ),
                                ),
                              Text(
                                pack.subtitle,
                                style: TextStyle(
                                  color: ZarColors.ink.withOpacity(0.72),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ZarColors.gold,
                            foregroundColor: ZarColors.ink,
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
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
        backgroundColor: ZarColors.paperLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: ZarColors.woodMid, width: 2),
        ),
        title: Text(pack.title, style: const TextStyle(color: ZarColors.ink, fontWeight: FontWeight.w900)),
        content: Text(
          'شناسه محصول: ${pack.sku}\nمبلغ: ${pack.priceToman}\n\nآیا خرید آزمایشی انجام شود؟',
          style: const TextStyle(color: ZarColors.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('انصراف', style: TextStyle(color: ZarColors.ink)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ZarColors.gold,
              foregroundColor: ZarColors.ink,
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
            backgroundColor: ZarColors.woodDark,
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
            backgroundColor: ZarColors.paperLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: ZarColors.woodMid, width: 2),
            ),
            title: const Row(
              children: [
                Icon(Icons.ondemand_video_rounded, color: ZarColors.woodDark),
                SizedBox(width: 8),
                Text(
                  'تبلیغ جایزه‌دار تپسل',
                  style: TextStyle(color: ZarColors.ink, fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'در نسخه نهایی، ویدیوی تبلیغاتی تپسل اینجا پخش می‌شود.',
                  style: TextStyle(color: ZarColors.ink),
                ),
                const SizedBox(height: 14),
                Text(
                  secondsLeft > 0
                      ? 'صبر کن: ${toPersianDigits(secondsLeft)} ثانیه...'
                      : 'جایزه +${toPersianDigits(reward)} اشرفی آماده دریافت است!',
                  style: const TextStyle(
                    color: ZarColors.goldDark,
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: secondsLeft == 0 ? ZarColors.gold : Colors.grey.shade400,
                  foregroundColor: ZarColors.ink,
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
// پس‌زمینه میز چوبی و حاشیه فرش ایرانی + دکمه‌های برنزی
// ============================================================
class PersianDeskBackground extends StatelessWidget {
  final Widget child;
  const PersianDeskBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF28180E),
            Color(0xFF1F120A),
            Color(0xFF2C1510),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _PersianRugBackdropPainter()),
          ),
          child,
        ],
      ),
    );
  }
}

class _PersianRugBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // نوار گرم فرش ایرانی در نیمه پایینی پس‌زمینه (حس اصیل شبیه فندق)
    final rugTop = size.height * 0.56;
    final rugRect = Rect.fromLTWH(0, rugTop, size.width, size.height - rugTop);

    canvas.drawRect(
      rugRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            ZarColors.deskDark.withOpacity(0.1),
            ZarColors.rugCrimson.withOpacity(0.55),
            ZarColors.rugTeal.withOpacity(0.55),
          ],
        ).createShader(rugRect),
    );

    // نقوش هندسی ظریف قالی ایرانی در پس‌زمینه پایین
    final motifPaint = Paint()
      ..color = ZarColors.bronzeLight.withOpacity(0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    const step = 46.0;
    for (double y = rugTop + 18; y < size.height + step; y += step) {
      for (double x = 0; x < size.width + step; x += step) {
        final diamond = Path()
          ..moveTo(x, y - 16)
          ..lineTo(x + 16, y)
          ..lineTo(x, y + 16)
          ..lineTo(x - 16, y)
          ..close();
        canvas.drawPath(diamond, motifPaint);
        canvas.drawCircle(Offset(x, y), 3.2, motifPaint);
      }
    }

    // ریشه‌های کرم‌رنگ ظریف بالای فرش
    final fringePaint = Paint()
      ..color = ZarColors.paperEdge.withOpacity(0.28)
      ..strokeWidth = 2;
    for (double x = 8; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, rugTop - 8), Offset(x, rugTop + 4), fringePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SimorghEmblem extends StatelessWidget {
  final double size;
  const SimorghEmblem({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [ZarColors.woodMid, ZarColors.woodDark],
        ),
        border: Border.all(color: ZarColors.gold, width: 2.2),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: CustomPaint(painter: _SleekSimorghPainter()),
    );
  }
}

class _SleekSimorghPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [ZarColors.goldBright, ZarColors.gold],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final leftWing = Path()
      ..moveTo(w * 0.48, h * 0.56)
      ..quadraticBezierTo(w * 0.22, h * 0.48, w * 0.17, h * 0.28)
      ..quadraticBezierTo(w * 0.34, h * 0.34, w * 0.46, h * 0.44)
      ..close();
    final rightWing = Path()
      ..moveTo(w * 0.52, h * 0.56)
      ..quadraticBezierTo(w * 0.78, h * 0.48, w * 0.83, h * 0.28)
      ..quadraticBezierTo(w * 0.66, h * 0.34, w * 0.54, h * 0.44)
      ..close();
    final body = Path()
      ..moveTo(w * 0.50, h * 0.22)
      ..quadraticBezierTo(w * 0.58, h * 0.35, w * 0.54, h * 0.56)
      ..lineTo(w * 0.62, h * 0.78)
      ..lineTo(w * 0.50, h * 0.70)
      ..lineTo(w * 0.38, h * 0.78)
      ..lineTo(w * 0.46, h * 0.56)
      ..quadraticBezierTo(w * 0.42, h * 0.35, w * 0.50, h * 0.22)
      ..close();

    canvas.drawPath(leftWing, paint);
    canvas.drawPath(rightWing, paint);
    canvas.drawPath(body, paint);
    canvas.drawCircle(Offset(w * 0.50, h * 0.20), w * 0.045, Paint()..color = ZarColors.cardCream);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ParchmentGuideBanner extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const _ParchmentGuideBanner({
    required this.message,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ZarColors.paperLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ZarColors.bronzeMid, width: 1.8),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          const SimorghEmblem(size: 36),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message,
                  style: const TextStyle(
                    color: ZarColors.ink,
                    fontSize: 11.8,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                if (actionLabel != null && onActionTap != null) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ZarColors.woodMid,
                        foregroundColor: ZarColors.cardCream,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                      ),
                      onPressed: onActionTap,
                      child: Text(
                        actionLabel!,
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BronzeActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;
  final double height;

  const BronzeActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.isPrimary = true,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isPrimary
                ? [ZarColors.goldBright, ZarColors.gold]
                : [ZarColors.bronzeLight, ZarColors.bronzeMid],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ZarColors.woodDark, width: 2),
          boxShadow: [
            BoxShadow(
              color: isPrimary ? ZarColors.goldDark : ZarColors.bronzeDark,
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: ZarColors.ink, size: 25),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: ZarColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeBronzeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlightDot;

  const _HomeBronzeTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlightDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [ZarColors.woodMid, ZarColors.woodDark],
              ),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: ZarColors.bronzeMid, width: 1.5),
              boxShadow: const [
                BoxShadow(color: Colors.black45, offset: Offset(0, 3), blurRadius: 4),
              ],
            ),
            child: Column(
              children: [
                Icon(icon, color: ZarColors.goldBright, size: 22),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ZarColors.cardCream,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (highlightDot)
          Positioned(
            top: -3,
            right: -3,
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ZarColors.leafGreen,
                border: Border.all(color: ZarColors.cardCream, width: 1.4),
              ),
            ),
          ),
      ],
    );
  }
}

class _MiniWoodenBadgeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showDot;

  const _MiniWoodenBadgeButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [ZarColors.woodMid, ZarColors.woodDark],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ZarColors.bronzeMid, width: 1.3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: ZarColors.goldBright, size: 15),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: const TextStyle(
                    color: ZarColors.cardCream,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDot)
          Positioned(
            top: -3,
            right: -3,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ZarColors.leafGreen,
                border: Border.all(color: ZarColors.cardCream, width: 1.2),
              ),
            ),
          ),
      ],
    );
  }
}

// دکمه‌های بزرگ برنزی گوشه‌های پایین (سمت راست: چرخش | سمت چپ: لامپ)
class _CornerBronzeButton extends StatelessWidget {
  final IconData icon;
  final String subLabel;
  final VoidCallback onTap;
  final double turns;
  final bool dimmed;

  const _CornerBronzeButton({
    required this.icon,
    required this.subLabel,
    required this.onTap,
    this.turns = 0.0,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Opacity(
        opacity: dimmed ? 0.62 : 1.0,
        child: Container(
          width: 78,
          height: 54,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [ZarColors.bronzeLight, ZarColors.bronzeMid, ZarColors.bronzeDark],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ZarColors.woodFrame, width: 2.2),
            boxShadow: const [
              BoxShadow(color: Colors.black54, offset: Offset(0, 3), blurRadius: 5),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [ZarColors.woodLight, ZarColors.woodMid],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ZarColors.goldBright.withOpacity(0.55), width: 1),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedRotation(
                  turns: turns,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutBack,
                  child: Icon(icon, color: ZarColors.cardCream, size: 24),
                ),
                Text(
                  subLabel,
                  style: const TextStyle(
                    color: ZarColors.goldBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactHintTile extends StatelessWidget {
  final IconData icon;
  final int cost;
  final bool canAfford;
  final bool active;
  final VoidCallback onTap;

  const _CompactHintTile({
    required this.icon,
    required this.cost,
    required this.canAfford,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: Opacity(
        opacity: canAfford ? 1.0 : 0.56,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [ZarColors.leafGreen, ZarColors.leafGreenDark],
                  )
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ZarColors.woodMid, ZarColors.woodDark],
                  ),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: active ? ZarColors.cardCream : ZarColors.bronzeMid,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(color: Colors.black45, offset: Offset(0, 2), blurRadius: 3),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                canAfford ? icon : Icons.lock_rounded,
                color: ZarColors.cardCream,
                size: 19,
              ),
              Text(
                toPersianDigits(cost),
                style: const TextStyle(
                  color: ZarColors.goldBright,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
