import 'dart:async';
import 'dart:math';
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
// مدل مراحل دیوان زرنگار (۳۰ مرحله در ۳ دفتر)
// ============================================================
class ZarLevel {
  final int number;
  final String chapter;
  final List<String> letters;
  final List<String> words;
  final List<String> extraWords;

  const ZarLevel({
    required this.number,
    required this.chapter,
    required this.letters,
    required this.words,
    required this.extraWords,
  });
}

const List<ZarLevel> kZarLevels = [
  // دفتر اول: دیباچه (مرحله ۱: تمرینی همراه با سیمرغ)
  ZarLevel(
    number: 1,
    chapter: 'دفتر اول: دیباچه',
    letters: ['م', 'ا', 'ر'],
    words: ['مار', 'رام'],
    extraWords: ['امر'],
  ),
  ZarLevel(
    number: 2,
    chapter: 'دفتر اول: دیباچه',
    letters: ['س', 'ب', 'ز'],
    words: ['سبز', 'بز', 'بس'],
    extraWords: [],
  ),
  ZarLevel(
    number: 3,
    chapter: 'دفتر اول: دیباچه',
    letters: ['د', 'ر', 'س'],
    words: ['درس', 'سرد', 'در', 'سر'],
    extraWords: ['سد'],
  ),
  ZarLevel(
    number: 4,
    chapter: 'دفتر اول: دیباچه',
    letters: ['ن', 'ا', 'م', 'ه'],
    words: ['نامه', 'نام', 'ماه', 'نم'],
    extraWords: ['هم', 'من', 'هان', 'امن'],
  ),
  ZarLevel(
    number: 5,
    chapter: 'دفتر اول: دیباچه',
    letters: ['ب', 'ا', 'ر', 'ا', 'ن'],
    words: ['باران', 'انار', 'بار', 'نار'],
    extraWords: ['بان', 'ران', 'ابر', 'ناب', 'رب'],
  ),
  ZarLevel(
    number: 6,
    chapter: 'دفتر اول: دیباچه',
    letters: ['د', 'س', 'ت', 'ر'],
    words: ['درست', 'دست', 'سرد', 'ترس'],
    extraWords: ['درس', 'در', 'سر', 'تر', 'سد'],
  ),
  ZarLevel(
    number: 7,
    chapter: 'دفتر اول: دیباچه',
    letters: ['ش', 'ی', 'ر', 'ن'],
    words: ['شیر', 'ریش', 'نیش', 'نشر'],
    extraWords: ['شنی', 'شر', 'شن'],
  ),
  ZarLevel(
    number: 8,
    chapter: 'دفتر اول: دیباچه',
    letters: ['گ', 'ل', 'ا', 'ب'],
    words: ['گلاب', 'بال', 'گل', 'لب'],
    extraWords: ['بلا'],
  ),
  ZarLevel(
    number: 9,
    chapter: 'دفتر اول: دیباچه',
    letters: ['س', 'ت', 'ا', 'ر', 'ه'],
    words: ['ستاره', 'راست', 'تار', 'سار', 'ترس'],
    extraWords: ['است', 'سر', 'تر', 'سه', 'تاس', 'سرا', 'هرات'],
  ),
  ZarLevel(
    number: 10,
    chapter: 'دفتر اول: دیباچه',
    letters: ['د', 'ر', 'ی', 'ا'],
    words: ['دریا', 'یاد', 'یار', 'دیر', 'دار'],
    extraWords: ['رد', 'در', 'راد'],
  ),

  // دفتر دوم: گلستان
  ZarLevel(
    number: 11,
    chapter: 'دفتر دوم: گلستان',
    letters: ['ک', 'ت', 'ا', 'ب'],
    words: ['کتاب', 'تاب', 'باک', 'کت', 'تک'],
    extraWords: ['تاک', 'با'],
  ),
  ZarLevel(
    number: 12,
    chapter: 'دفتر دوم: گلستان',
    letters: ['ب', 'ه', 'ا', 'ر', 'ن'],
    words: ['بهار', 'نهر', 'بره', 'ناب', 'انبر'],
    extraWords: ['بار', 'نار', 'ابر', 'راه', 'هنر', 'بهر', 'هر', 'به', 'ران'],
  ),
  ZarLevel(
    number: 13,
    chapter: 'دفتر دوم: گلستان',
    letters: ['ش', 'م', 'ش', 'ی', 'ر'],
    words: ['شمشیر', 'شیر', 'ریش', 'شمش', 'شرم'],
    extraWords: ['مشیر', 'میش', 'شر'],
  ),
  ZarLevel(
    number: 14,
    chapter: 'دفتر دوم: گلستان',
    letters: ['پ', 'ر', 'و', 'ا', 'ز'],
    words: ['پرواز', 'راز', 'روز', 'پارو', 'زور'],
    extraWords: ['پرز', 'پر', 'زر', 'او'],
  ),
  ZarLevel(
    number: 15,
    chapter: 'دفتر دوم: گلستان',
    letters: ['خ', 'و', 'ر', 'ش', 'ی', 'د'],
    words: ['خورشید', 'خورد', 'شیر', 'دور', 'شور', 'ریش'],
    extraWords: ['خوش', 'دوش', 'خرد', 'خور', 'رود', 'دیر', 'شید', 'در', 'رد', 'خود', 'شود', 'روش'],
  ),
  ZarLevel(
    number: 16,
    chapter: 'دفتر دوم: گلستان',
    letters: ['گ', 'ل', 'س', 'ت', 'ا', 'ن'],
    words: ['گلستان', 'سنگ', 'تنگ', 'سال', 'گل', 'لنگ'],
    extraWords: ['گسل', 'تاس', 'سگ', 'است', 'گالن'],
  ),
  ZarLevel(
    number: 17,
    chapter: 'دفتر دوم: گلستان',
    letters: ['ش', 'ی', 'ر', 'ا', 'ز'],
    words: ['شیراز', 'شیر', 'راز', 'ریش', 'زیر'],
    extraWords: ['زار', 'زاری', 'زر', 'شر'],
  ),
  ZarLevel(
    number: 18,
    chapter: 'دفتر دوم: گلستان',
    letters: ['ف', 'ی', 'ر', 'و', 'ز', 'ه'],
    words: ['فیروزه', 'فیروز', 'روز', 'زیر', 'زور', 'فرز'],
    extraWords: ['روزه', 'زهر', 'فوز', 'رز', 'زر', 'هر', 'هرز'],
  ),
  ZarLevel(
    number: 19,
    chapter: 'دفتر دوم: گلستان',
    letters: ['م', 'ه', 'ت', 'ا', 'ب'],
    words: ['مهتاب', 'ماه', 'تاب', 'مات', 'بام'],
    extraWords: ['بها', 'هم', 'ته', 'به', 'تم'],
  ),
  ZarLevel(
    number: 20,
    chapter: 'دفتر دوم: گلستان',
    letters: ['د', 'ی', 'و', 'ا', 'ن'],
    words: ['دیوان', 'دیو', 'دین', 'یاد', 'نوا'],
    extraWords: ['وان', 'دان', 'دون', 'نود', 'این'],
  ),

  // دفتر سوم: گنجینه
  ZarLevel(
    number: 21,
    chapter: 'دفتر سوم: گنجینه',
    letters: ['ز', 'ر', 'ن', 'گ', 'ا', 'ر'],
    words: ['زرنگار', 'زرنگ', 'نگار', 'رنگ', 'گران', 'زار'],
    extraWords: ['راز', 'نار', 'ران', 'گاز', 'زر', 'رز', 'ارز', 'گرز', 'گزار', 'نزار', 'زنگ', 'زنگار'],
  ),
  ZarLevel(
    number: 22,
    chapter: 'دفتر سوم: گنجینه',
    letters: ['س', 'ی', 'م', 'ر', 'غ'],
    words: ['سیمرغ', 'سیم', 'سیر', 'مرغ', 'غم'],
    extraWords: ['رسم', 'سم', 'سر', 'می', 'سرم', 'مس'],
  ),
  ZarLevel(
    number: 23,
    chapter: 'دفتر سوم: گنجینه',
    letters: ['پ', 'ا', 'د', 'ش', 'ا', 'ه'],
    words: ['پادشاه', 'شاه', 'شاد', 'پاشا', 'پاد', 'پشه'],
    extraWords: ['پاش', 'پا', 'ده', 'شهد'],
  ),
  ZarLevel(
    number: 24,
    chapter: 'دفتر سوم: گنجینه',
    letters: ['ک', 'ا', 'ش', 'ا', 'ن', 'ه'],
    words: ['کاشانه', 'کاشان', 'شانه', 'کاش', 'شان', 'اشک'],
    extraWords: ['کان', 'کاه', 'شاه', 'نه', 'که'],
  ),
  ZarLevel(
    number: 25,
    chapter: 'دفتر سوم: گنجینه',
    letters: ['ش', 'ا', 'ه', 'ک', 'ا', 'ر'],
    words: ['شاهکار', 'شاه', 'کار', 'شکار', 'شکر', 'راه'],
    extraWords: ['کاه', 'اشک', 'کاش', 'ره', 'کر', 'شر', 'کش', 'که', 'شار'],
  ),
  ZarLevel(
    number: 26,
    chapter: 'دفتر سوم: گنجینه',
    letters: ['ن', 'ی', 'ل', 'و', 'ف', 'ر'],
    words: ['نیلوفر', 'نور', 'فیل', 'روی', 'نفر', 'فنی'],
    extraWords: ['فن', 'فرو', 'فر', 'لور', 'رون', 'ویر'],
  ),
  ZarLevel(
    number: 27,
    chapter: 'دفتر سوم: گنجینه',
    letters: ['ک', 'ه', 'ک', 'ش', 'ا', 'ن'],
    words: ['کهکشان', 'شانه', 'کاش', 'شاه', 'اشک', 'کاه'],
    extraWords: ['شان', 'کان', 'کک', 'کش', 'شن', 'که', 'نه', 'شکن', 'کنش', 'شک', 'کشک'],
  ),
  ZarLevel(
    number: 28,
    chapter: 'دفتر سوم: گنجینه',
    letters: ['د', 'ر', 'خ', 'ش', 'ا', 'ن'],
    words: ['درخشان', 'درخش', 'شان', 'شاد', 'خرد', 'دار'],
    extraWords: ['رخش', 'نار', 'ران', 'خان', 'دان', 'شاخ', 'در', 'رد', 'نخ', 'شر', 'شن', 'خند'],
  ),
  ZarLevel(
    number: 29,
    chapter: 'دفتر سوم: گنجینه',
    letters: ['ا', 'ص', 'ف', 'ه', 'ا', 'ن'],
    words: ['اصفهان', 'صفا', 'نصف', 'صنف', 'فنا', 'صف'],
    extraWords: ['فان', 'نه', 'اهن'],
  ),
  ZarLevel(
    number: 30,
    chapter: 'دفتر سوم: گنجینه',
    letters: ['گ', 'ن', 'ج', 'ی', 'ن', 'ه'],
    words: ['گنجینه', 'گنج', 'جنگ', 'نگین', 'گنه', 'جین'],
    extraWords: ['جن', 'جنی', 'نی', 'نه', 'جنگی'],
  ),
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
    notifyListeners();
    return reward;
  }

  Future<void> addAshrafi(int amount) async {
    ashrafi += amount;
    await _save();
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
// صفحه ریشه و صفحه اصلی با سیمرغ راهنما
// ============================================================
class ZarnegarRoot extends StatefulWidget {
  const ZarnegarRoot({super.key});

  @override
  State<ZarnegarRoot> createState() => _ZarnegarRootState();
}

class _ZarnegarRootState extends State<ZarnegarRoot> {
  final GameProgress _progress = GameProgress();

  @override
  void initState() {
    super.initState();
    _progress.load();
  }

  @override
  void dispose() {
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
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              children: [
                // نوار بالایی: اشرفی + جایزه روزانه + بازارچه
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AshrafiBadge(
                      amount: progress.ashrafi,
                      onTap: () => _openStore(context),
                    ),
                    Row(
                      children: [
                        _TopPillButton(
                          icon: Icons.card_giftcard_rounded,
                          label: 'جایزه',
                          highlight: progress.canClaimDaily,
                          onTap: () => _showDailyRewardDialog(context),
                        ),
                        const SizedBox(width: 8),
                        _TopPillButton(
                          icon: Icons.storefront_rounded,
                          label: 'بازارچه',
                          onTap: () => _openStore(context),
                        ),
                      ],
                    ),
                  ],
                ),

                const Spacer(),

                // سیمرغ کوچولو + لوگوی سه‌بعدی زرنگار
                const SimorghMascot(size: 112, mood: SimorghMood.cheering),
                const SizedBox(height: 2),
                const _Zarnegar3DLogo(),
                const SizedBox(height: 12),

                // حباب پیام خوش‌آمدگویی سیمرغ
                SimorghSpeechBubble(
                  showAvatar: false,
                  message: isFirstTime
                      ? 'سلام قهرمان! من سیمرغ راهنمای توأم! بزن روی دکمه پایین تا بازی اول رو با هم تمرینی بریم!'
                      : 'خوش برگشتی رفیق! آماده‌ای مرحله ${toPersianDigits(progress.unlockedStage)} رو بترکونی و اشرفی جمع کنی؟',
                ),
                const SizedBox(height: 16),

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
                              fontSize: 15,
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
                const SizedBox(height: 18),

                // دکمه اصلی سه‌بعدی شروع بازی
                JuicyButton(
                  label: isFirstTime
                      ? 'شروع بازی تمرینی با سیمرغ'
                      : 'شروع مرحله ${toPersianDigits(progress.unlockedStage)}',
                  icon: Icons.play_arrow_rounded,
                  onTap: () {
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
                        onTap: () => _showLevelsSheet(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SecondaryActionTile(
                        icon: Icons.school_rounded,
                        label: 'تمرین با سیمرغ',
                        color: ZarColors.coral,
                        onTap: () {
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
                        onTap: () => showRewardedVideoDialog(context, progress),
                      ),
                    ),
                  ],
                ),

                const Spacer(),
                Text(
                  'زرنگار نسخه ۱.۱ • آماده انتشار در بازار و مایکت',
                  style: TextStyle(
                    color: ZarColors.tileIvory.withOpacity(0.65),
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
                'فهرست مراحل دیوان زرنگار',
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
                                    fontSize: 18,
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
// صفحه اصلی بازی با چرخ حروف، سیمرغ راهنما و ۴ راهنما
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

  // وضعیت آموزش تعاملی سیمرغ
  _TutorialStep _tutorialStep = _TutorialStep.none;
  late AnimationController _guideAnimController;

  // پیام‌های زنده سیمرغ در طول بازی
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

  // پیدا کردن کلمه هدف بعدی برای نمایش نور راهنمای سیمرغ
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
    final firstWord = _nextUnsolvedWord() ?? _level.words.first;
    setState(() {
      _tutorialStep = _TutorialStep.swipeFirstWord;
      _simorghMood = SimorghMood.guiding;
      _simorghMessage =
          'انگشتت رو روی حروف بذار و به ترتیب ${_formatWordSteps(firstWord)} بکش تا «$firstWord» ساخته بشه!';
    });
  }

  void _advanceTutorialFromHints() {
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
          } else if (_selectedIndices.length >= 2 &&
              _selectedIndices[_selectedIndices.length - 2] == i) {
            _selectedIndices.removeLast();
            HapticFeedback.selectionClick();
          } else if (!_selectedIndices.contains(i)) {
            _selectedIndices.add(i);
            HapticFeedback.selectionClick();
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

    // بررسی کلمات اصلی مرحله
    final matchIndex = _level.words.indexOf(word);
    if (matchIndex != -1) {
      if (_isWordSolved(matchIndex)) {
        _setSimorghStatus('واژه «$word» رو قبلاً پیدا کردی رفیق!', SimorghMood.guiding);
        return;
      }
      HapticFeedback.mediumImpact();
      setState(() {
        for (int c = 0; c < _level.words[matchIndex].length; c++) {
          _revealedCells[matchIndex]!.add(c);
        }
      });

      if (_allWordsSolved()) {
        await _onStageComplete();
        return;
      }

      // پیشروی هوشمند در آموزش مرحله ۱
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

    // بررسی کلمات اضافه برای صندوق جایزه
    if (_level.extraWords.contains(word)) {
      if (_foundExtraWords.contains(word)) {
        _setSimorghStatus('این واژه اضافه قبلاً رفته تو صندوق!', SimorghMood.guiding);
      } else {
        HapticFeedback.lightImpact();
        _foundExtraWords.add(word);
        final earnedChest = await widget.progress.recordExtraWord();
        if (earnedChest) {
          _setSimorghStatus('هورا! صندوق واژه‌های اضافه پر شد و +۲۵ اشرفی گرفتی!', SimorghMood.cheering);
        } else {
          _setSimorghStatus(
            'عالی! «$word» واژه اضافه بود! (${toPersianDigits(widget.progress.extraWordsProgress)} از ۵ تا جایزه)',
            SimorghMood.cheering,
          );
        }
      }
      return;
    }

    HapticFeedback.lightImpact();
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
                        ? 'کل دیوان زرنگار رو فتح کردی!'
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
    // TODO: جایگزین کردن با تبلیغ تمام‌صفحه تپسل (Tapsell Interstitial)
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

  // ============================================================
  // ۴ راهنمای بازی + قفل خودکار زیر ۴۰ اشرفی
  // ============================================================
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
    setState(() {
      _magnifierMode = false;
      _revealedCells[pick.key]!.add(pick.value);
    });
    _setSimorghStatus('بفرما! یه حرف برات با لامپ روشن کردم!', SimorghMood.cheering);
    if (_allWordsSolved()) await _onStageComplete();
  }

  void _toggleMagnifierHint() {
    if (_tutorialStep != _TutorialStep.none) {
      _setSimorghStatus('توی مرحله تمرینی اشرفیت رو نگه دار، با هم راحت حلش می‌کنیم!', SimorghMood.guiding, persist: true);
      return;
    }
    if (_magnifierMode) {
      setState(() => _magnifierMode = false);
      return;
    }
    if (widget.progress.ashrafi < GameProgress.costMagnifier) {
      _showInsufficientAshrafiSheet(GameProgress.costMagnifier, 'ذره‌بین');
      return;
    }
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
    setState(() {
      _magnifierMode = false;
      _revealedCells[wordIdx]!.add(charIdx);
    });
    _setSimorghStatus('انتخاب عالی! خونه دلخواهت باز شد!', SimorghMood.cheering);
    if (_allWordsSolved()) await _onStageComplete();
  }

  Future<void> _useBombHint() async {
    if (_tutorialStep != _TutorialStep.none) {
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
        final wheelSize = (screenWidth * 0.62).clamp(210.0, 265.0);
        final highlightHints = _tutorialStep == _TutorialStep.explainHints;

        return Scaffold(
          body: SunburstBackground(
            child: SafeArea(
              child: Column(
                children: [
                  // نوار بالایی صفحه بازی
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: ZarColors.tealDeep.withOpacity(0.85),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: ZarColors.goldBright, width: 1.6),
                            ),
                            child: const Icon(Icons.arrow_back_rounded, color: ZarColors.goldBright, size: 22),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: ZarColors.tealDeep.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(18),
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
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                _level.chapter,
                                style: TextStyle(
                                  color: ZarColors.tileIvory.withOpacity(0.85),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AshrafiBadge(
                          amount: widget.progress.ashrafi,
                          onTap: () {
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

                  // حباب راهنمای سیمرغ کوچولو (هم در آموزش مرحله ۱ و هم در طول کل بازی)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 2),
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
                                (screenWidth / (word.length + 3.1)).clamp(36.0, 50.0);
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
                                            fontSize: 22,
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
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 5),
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
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // چرخ حروف شاد با نور راهنمای سیمرغ در مرحله اول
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
                              // دکمه بُرزدن حروف در مرکز چرخ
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
                              // کاشی‌های دایره‌ای سه‌بعدی حروف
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
                                          fontSize: 25,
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

                  // نوار ۴ راهنما + دکمه ویدیوی رایگان (با هایلایت طلایی هنگام آموزش سیمرغ)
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
                          onTap: () => showRewardedVideoDialog(context, widget.progress),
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

    // حلقه پرانرژی فیروزه‌ای-طلایی چرخ
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          ZarColors.bubbleCream.withOpacity(0.95),
          const Color(0xFFFFE7A8).withOpacity(0.92),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius));
    canvas.drawCircle(center, outerRadius, bgPaint);

    // حاشیه طلایی ضخیم سه‌بعدی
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

    // مسیر نورانی آموزش سیمرغ در مرحله اول (وقتی بازیکن هنوز نکشیده)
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

      canvas.drawCircle(
        dot,
        15,
        Paint()..color = ZarColors.coral.withOpacity(0.35),
      );
      canvas.drawCircle(
        dot,
        8,
        Paint()..color = ZarColors.coral,
      );
      canvas.drawCircle(
        dot,
        3.5,
        Paint()..color = Colors.white,
      );
    }

    // خط اتصال طلایی هنگام کشیدن انگشت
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
// بازارچه اشرفی (۶ بسته + حذف تبلیغات - آماده درگاه بازار)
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
                // کارت ویدیوی رایگان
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
                        onPressed: () => showRewardedVideoDialog(context, progress),
                        child: const Text('دریافت', style: TextStyle(fontWeight: FontWeight.w900)),
                      ),
                    ],
                  ),
                ),

                // لیست بسته‌های پولی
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
                          onPressed: () => _confirmTestPurchase(context, pack),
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
// دیالوگ تبلیغ ویدیویی جایزه‌دار (آماده اتصال به تپسل)
// ============================================================
Future<void> showRewardedVideoDialog(
  BuildContext context,
  GameProgress progress, {
  int? bonusAmount,
}) async {
  // TODO: جایگزین کردن با TapsellPlus.instance.showRewardedVideoAd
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

    // هاله طلایی نرم پشت سیمرغ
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

    // بال چپ و راست (رنگارنگ: فیروزه‌ای، نارنجی مرجانی و طلایی)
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

    // کاکل پرهای رنگی روی سر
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

    // بدن تپل فیروزه‌ای
    final bodyRect = Rect.fromCenter(center: Offset(c.dx, c.dy + h * 0.12), width: w * 0.48, height: h * 0.42);
    canvas.drawOval(bodyRect, Paint()..color = ZarColors.tealBright);
    canvas.drawOval(
      bodyRect,
      Paint()
        ..color = ZarColors.outlineBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.4, w * 0.022),
    );

    // شکم کرم-هلویی گرم
    final bellyRect = Rect.fromCenter(center: Offset(c.dx, c.dy + h * 0.15), width: w * 0.30, height: h * 0.28);
    canvas.drawOval(bellyRect, Paint()..color = const Color(0xFFFFE0B5));

    // گردنبند اشرفی طلایی کوچک
    canvas.drawCircle(
      Offset(c.dx, c.dy + h * 0.17),
      w * 0.065,
      Paint()..color = ZarColors.gold,
    );
    canvas.drawCircle(
      Offset(c.dx, c.dy + h * 0.17),
      w * 0.065,
      Paint()
        ..color = ZarColors.outlineBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, w * 0.015),
    );

    // سر بانمک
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

    // تاج کوچک طلایی شاهانه با نگین فیروزه‌ای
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

    // چشم‌های بزرگ و درخشان
    for (final dir in [-1.0, 1.0]) {
      final eyeCenter = Offset(headCenter.dx + dir * w * 0.095, headCenter.dy - h * 0.01);
      canvas.drawCircle(eyeCenter, w * 0.052, Paint()..color = ZarColors.outlineBrown);
      canvas.drawCircle(
        Offset(eyeCenter.dx - w * 0.016, eyeCenter.dy - w * 0.018),
        w * 0.018,
        Paint()..color = Colors.white,
      );
      // لپ‌های گلگون
      canvas.drawCircle(
        Offset(headCenter.dx + dir * w * 0.14, headCenter.dy + h * 0.05),
        w * 0.036,
        Paint()..color = ZarColors.coral.withOpacity(0.45),
      );
    }

    // منقار خندان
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
                    fontWeight: FontWeight.w800,
                    height: 1.45,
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

    // هاله گرم طلایی وسط پس‌زمینه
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

    // جرقه‌های ریز درخشان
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
            fontSize: 46,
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
              fontSize: 46,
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
    this.height = 58,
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
                fontSize: 18,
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
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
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
            const Icon(Icons.monetization_on_rounded, color: ZarColors.goldDeep, size: 20),
            const SizedBox(width: 5),
            Text(
              toPersianDigits(amount),
              style: const TextStyle(
                color: ZarColors.outlineBrown,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(Icons.add_circle_rounded, color: ZarColors.tealMid, size: 18),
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
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: highlight ? ZarColors.coral : ZarColors.tealDeep.withOpacity(0.85),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ZarColors.goldBright, width: 1.6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 17),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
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
