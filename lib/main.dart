import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'levels.dart';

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

// ============================================================
// موتور صوتی زرنگار (موزیک سنتی پس‌زمینه + افکت‌های صوتی بدون تداخل)
// ============================================================
class SoundManager extends ChangeNotifier {
  SoundManager._();
  static final SoundManager instance = SoundManager._();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final List<AudioPlayer> _sfxPool = List.generate(5, (_) => AudioPlayer());
  int _poolIndex = 0;

  bool musicEnabled = true;
  bool sfxEnabled = true;
  bool _initialized = false;
  bool _bgmStarted = false;

  static const AudioContext _bgmContext = AudioContext(
    android: AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.gain,
    ),
  );

  static const AudioContext _sfxContext = AudioContext(
    android: AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
  );

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      musicEnabled = prefs.getBool('zar_music_on') ?? true;
      sfxEnabled = prefs.getBool('zar_sfx_on') ?? true;

      await _bgmPlayer.setAudioContext(_bgmContext);
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.28);

      for (final p in _sfxPool) {
        await p.setAudioContext(_sfxContext);
        await p.setReleaseMode(ReleaseMode.stop);
      }

      if (musicEnabled) {
        await _startBgm();
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _startBgm() async {
    try {
      await _bgmPlayer.play(AssetSource('audio/bgm.wav'));
      _bgmStarted = true;
    } catch (_) {}
  }

  Future<void> toggleMusic() async {
    musicEnabled = !musicEnabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('zar_music_on', musicEnabled);
      if (musicEnabled) {
        if (_bgmStarted) {
          await _bgmPlayer.resume();
        } else {
          await _startBgm();
        }
      } else {
        await _bgmPlayer.pause();
      }
    } catch (_) {}
  }

  Future<void> toggleSfx() async {
    sfxEnabled = !sfxEnabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('zar_sfx_on', sfxEnabled);
      if (sfxEnabled) playTap();
    } catch (_) {}
  }

  Future<void> onLifecycleChange(AppLifecycleState state) async {
    if (!_initialized) return;
    try {
      if (state == AppLifecycleState.paused ||
          state == AppLifecycleState.inactive ||
          state == AppLifecycleState.hidden) {
        await _bgmPlayer.pause();
      } else if (state == AppLifecycleState.resumed && musicEnabled) {
        if (_bgmStarted) {
          await _bgmPlayer.resume();
        } else {
          await _startBgm();
        }
      }
    } catch (_) {}
  }

  Future<void> _playSfx(String fileName, {double volume = 0.85}) async {
    if (!sfxEnabled) return;
    try {
      final player = _sfxPool[_poolIndex];
      _poolIndex = (_poolIndex + 1) % _sfxPool.length;
      await player.stop();
      await player.setVolume(volume);
      await player.play(AssetSource('audio/$fileName'));
    } catch (_) {}
  }

  void playTap() => _playSfx('tap.wav', volume: 0.65);
  void playLetter(int index) {
    final safeIdx = index.clamp(0, 6);
    _playSfx('letter_$safeIdx.wav', volume: 0.80);
  }
  void playWordOk() => _playSfx('word_ok.wav', volume: 0.90);
  void playExtraWord() => _playSfx('extra_word.wav', volume: 0.90);
  void playWrong() => _playSfx('wrong.wav', volume: 0.70);
  void playCoin() => _playSfx('coin.wav', volume: 0.90);
  void playHint() => _playSfx('hint.wav', volume: 0.85);
  void playWin() => _playSfx('win.wav', volume: 0.95);
}

// پالت رنگی شاد، گرم و سه‌بعدی (ست با آیکون جدید سیمرغ زرنگار)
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
    unlockedStage = (prefs.getInt('zar_stage') ?? 1).clamp(1, kZarLevels.length);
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
      SoundManager.instance.playCoin();
    } else {
      SoundManager.instance.playExtraWord();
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
// صفحه ریشه (مدیریت لودینگ و قطع موزیک هنگام خروج از برنامه)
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
    _progress.load
