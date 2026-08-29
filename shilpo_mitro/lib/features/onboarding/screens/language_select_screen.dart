import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class LanguageSelectScreen extends ConsumerStatefulWidget {
  const LanguageSelectScreen({super.key});

  @override
  ConsumerState<LanguageSelectScreen> createState() => _LanguageSelectScreenState();
}

class _LanguageSelectScreenState extends ConsumerState<LanguageSelectScreen> {
  final List<LanguageCardData> languages = const [
    LanguageCardData(
      name: 'Bengali',
      native: 'বাংলা',
      icon: 'বা',
      festivalTitle: 'দুর্গোৎসব ও আলপনা',
      festivalSubtitle: 'Durga Puja & Alpona',
      festivalEmoji: '🌺',
      gradientColors: [Color(0xFF800000), Color(0xFFC73E1D), Color(0xFFE65100)],
      accentColor: Color(0xFFFFD54F),
    ),
    LanguageCardData(
      name: 'Hindi',
      native: 'हिन्दी',
      icon: 'हि',
      festivalTitle: 'दशहरा व दीपोत्सव',
      festivalSubtitle: 'Dussehra & Diwali',
      festivalEmoji: '🪔',
      gradientColors: [Color(0xFFBF360C), Color(0xFFE65100), Color(0xFFFF8F00)],
      accentColor: Color(0xFFFFE082),
    ),
    LanguageCardData(
      name: 'English',
      native: 'English',
      icon: 'E',
      festivalTitle: 'Christmas & Joy',
      festivalSubtitle: 'Yuletide & Winter Lights',
      festivalEmoji: '🎄',
      gradientColors: [Color(0xFF0F381E), Color(0xFF1B5E20), Color(0xFF8B0000)],
      accentColor: Color(0xFFFFD700),
    ),
    LanguageCardData(
      name: 'Tamil',
      native: 'தமிழ்',
      icon: 'த',
      festivalTitle: 'பொங்கல் திருநாள்',
      festivalSubtitle: 'Pongal & Kolam Harvest',
      festivalEmoji: '🌾',
      gradientColors: [Color(0xFF1A237E), Color(0xFF283593), Color(0xFFF57F17)],
      accentColor: Color(0xFFFFEE58),
    ),
    LanguageCardData(
      name: 'Telugu',
      native: 'తెలుగు',
      icon: 'తె',
      festivalTitle: 'ఉగాది & బతుకమ్మ',
      festivalSubtitle: 'Ugadi & Floral Harmony',
      festivalEmoji: '🌸',
      gradientColors: [Color(0xFF4A148C), Color(0xFF6A1B9A), Color(0xFFE65100)],
      accentColor: Color(0xFFFFD54F),
    ),
    LanguageCardData(
      name: 'Marathi',
      native: 'मराठी',
      icon: 'म',
      festivalTitle: 'गुढीपाडवा व गणेशोत्सव',
      festivalSubtitle: 'Gudi Padwa & Ganeshotsav',
      festivalEmoji: '🚩',
      gradientColors: [Color(0xFF880E4F), Color(0xFFD84315), Color(0xFFFFA000)],
      accentColor: Color(0xFFFFF176),
    ),
    LanguageCardData(
      name: 'Gujarati',
      native: 'ગુજરાતી',
      icon: 'ગુ',
      festivalTitle: 'નવરાત્રી ગરબા',
      festivalSubtitle: 'Navratri Garba & Dandiya',
      festivalEmoji: '🪘',
      gradientColors: [Color(0xFF004D40), Color(0xFF00695C), Color(0xFFAD1457)],
      accentColor: Color(0xFF80DEEA),
    ),
    LanguageCardData(
      name: 'Kannada',
      native: 'ಕನ್ನಡ',
      icon: 'ಕ',
      festivalTitle: 'ಮೈಸೂರು ದಸರಾ',
      festivalSubtitle: 'Mysuru Dasara & Heritage',
      festivalEmoji: '👑',
      gradientColors: [Color(0xFF4E342E), Color(0xFFB71C1C), Color(0xFFFF8F00)],
      accentColor: Color(0xFFFFE082),
    ),
    LanguageCardData(
      name: 'Odia',
      native: 'ଓଡ଼ିଆ',
      icon: 'ଓ',
      festivalTitle: 'ରଥଯାତ୍ରା ଓ ପଟ୍ଟଚିତ୍ର',
      festivalSubtitle: 'Rath Yatra & Heritage',
      festivalEmoji: '🚩',
      gradientColors: [Color(0xFF5D1049), Color(0xFFB71C1C), Color(0xFFE65100)],
      accentColor: Color(0xFFFFD54F),
    ),
    LanguageCardData(
      name: 'Punjabi',
      native: 'ਪੰਜਾਬੀ',
      icon: 'ਪੰ',
      festivalTitle: 'ਵੈਸਾਖੀ ਤੇ ਭੰਗੜਾ',
      festivalSubtitle: 'Baisakhi & Lohri Beats',
      festivalEmoji: '🥁',
      gradientColors: [Color(0xFFE65100), Color(0xFFF57F17), Color(0xFF0D47A1)],
      accentColor: Color(0xFFFFF59D),
    ),
  ];

  String _localSelectedLang = 'Bengali';

  @override
  void initState() {
    super.initState();
    _localSelectedLang = ref.read(selectedLanguageProvider);
  }

  Future<void> _handleContinue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', _localSelectedLang);
    ref.read(selectedLanguageProvider.notifier).state = _localSelectedLang;
    if (mounted) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        context.go('/seller/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLoc(_localSelectedLang);

    return Scaffold(
      backgroundColor: const Color(0xFF0C0F17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        title: Text(
          loc.chooseLanguageTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
              child: Text(
                loc.chooseLanguageSub,
                style: TextStyle(color: goldenYellow.withValues(alpha: 0.9), fontSize: 13.5),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.35,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: languages.length,
                itemBuilder: (context, index) {
                  final lang = languages[index];
                  final isSelected = _localSelectedLang == lang.name;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _localSelectedLang = lang.name;
                      });
                      ref.read(selectedLanguageProvider.notifier).state = lang.name;
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: lang.gradientColors,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected ? Colors.white : lang.accentColor.withValues(alpha: 0.4),
                          width: isSelected ? 3.0 : 1.2,
                        ),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: lang.accentColor.withValues(alpha: 0.55),
                              blurRadius: 16,
                              spreadRadius: 2,
                              offset: const Offset(0, 4),
                            )
                          else
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Background festive watermark pattern
                          Positioned(
                            right: -8,
                            bottom: -8,
                            child: Opacity(
                              opacity: 0.18,
                              child: Text(
                                lang.festivalEmoji,
                                style: const TextStyle(fontSize: 64),
                              ),
                            ),
                          ),

                          // Card Contents
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.25),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected ? Colors.white : lang.accentColor,
                                          width: 1.5,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        lang.icon,
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: isSelected ? Colors.white : lang.accentColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      lang.festivalEmoji,
                                      style: const TextStyle(fontSize: 20),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            lang.native,
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              shadows: [
                                                Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 1)),
                                              ],
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      lang.festivalTitle,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: lang.accentColor,
                                        fontWeight: FontWeight.w600,
                                        shadows: const [
                                          Shadow(color: Colors.black54, blurRadius: 3),
                                        ],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      lang.festivalSubtitle,
                                      style: TextStyle(
                                        fontSize: 8.5,
                                        color: Colors.white.withValues(alpha: 0.8),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: ElevatedButton(
                onPressed: _handleContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: saffronGold,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  elevation: 6,
                  shadowColor: saffronGold.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      loc.continueBtn,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LanguageCardData {
  final String name;
  final String native;
  final String icon;
  final String festivalTitle;
  final String festivalSubtitle;
  final String festivalEmoji;
  final List<Color> gradientColors;
  final Color accentColor;

  const LanguageCardData({
    required this.name,
    required this.native,
    required this.icon,
    required this.festivalTitle,
    required this.festivalSubtitle,
    required this.festivalEmoji,
    required this.gradientColors,
    required this.accentColor,
  });
}
