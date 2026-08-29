import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/core/constants/indian_states.dart';
import 'package:shilpo_mitro/core/services/auth_service.dart';
import 'package:shilpo_mitro/core/widgets/interactive_craft_background.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class SellerAuthScreen extends ConsumerStatefulWidget {
  const SellerAuthScreen({super.key});

  @override
  ConsumerState<SellerAuthScreen> createState() => _SellerAuthScreenState();
}

class _SellerAuthScreenState extends ConsumerState<SellerAuthScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isSignInMode = true;
  bool _rememberMe = true;
  int _resendCountdown = 30;

  final TextEditingController _phoneController = TextEditingController();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  final TextEditingController _nameController =
      TextEditingController(text: 'রামেশ্বরী দেবী');
  final TextEditingController _districtController =
      TextEditingController(text: 'শান্তিপুর, নদীয়া');
  final TextEditingController _govtIdController = TextEditingController();

  final Set<String> _selectedCrafts = {'weaving'};
  String _selectedState = 'West Bengal';

  final List<IndianState> _states = IndianStates.all;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final savedPhone = await _authService.getSavedPhone();
    if (savedPhone != null && savedPhone.isNotEmpty) {
      setState(() {
        _phoneController.text = savedPhone;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _phoneController.dispose();
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _otpFocusNodes) {
      f.dispose();
    }
    _nameController.dispose();
    _districtController.dispose();
    _govtIdController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 6) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // --- VALIDATION HANDLERS ---
  void _handleSendOtp(AppLoc loc) {
    final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '').trim();
    if (phone.length != 10) {
      _showErrorSnackBar(loc.errEnterValidPhone);
      return;
    }
    for (int i = 0; i < 6; i++) {
      _otpControllers[i].text = '${i + 1}';
    }
    _showSuccessSnackBar(loc.otpSentSuccess);
    _nextPage();
  }

  Future<void> _handleVerifyOtp(AppLoc loc) async {
    final otp = _otpControllers.map((c) => c.text.trim()).join();
    if (otp.length != 6) {
      _showErrorSnackBar(loc.errEnterOtp);
      return;
    }

    final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '').trim();
    await _authService.loginWithOtp(
      phone: phone,
      otp: otp,
      role: 'seller',
      rememberMe: _rememberMe,
      userName: _nameController.text,
    );

    _showSuccessSnackBar(loc.o_otpVerifiedSuccess);

    if (_isSignInMode) {
      ref.read(authStateProvider.notifier).state = true;
      context.go('/seller/dashboard');
    } else {
      _nextPage();
    }
  }

  void _handleNameSubmit(AppLoc loc) {
    if (_nameController.text.trim().isEmpty) {
      _showErrorSnackBar(loc.errEnterName);
      return;
    }
    _nextPage();
  }

  void _handleCraftSubmit(AppLoc loc) {
    if (_selectedCrafts.isEmpty) {
      _showErrorSnackBar(loc.errSelectCraft);
      return;
    }
    _nextPage();
  }

  void _handleRegionSubmit(AppLoc loc) {
    if (_districtController.text.trim().isEmpty) {
      _showErrorSnackBar(loc.errEnterDistrict);
      return;
    }
    _nextPage();
  }

  Future<void> _handleCompleteRegistration() async {
    final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '').trim();
    await _authService.registerWithOtp(
      phone: phone,
      otp: '123456',
      role: 'seller',
      name: _nameController.text,
      rememberMe: _rememberMe,
    );
    ref.read(authStateProvider.notifier).state = true;
    context.go('/seller/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0A08),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            if (_currentPage > 0) {
              _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
              );
            } else {
              context.pop();
            }
          },
        ),
        title: Text(
          loc.sellerAuthTitle(_currentPage + 1, 7),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            shadows: [Shadow(color: Colors.black, blurRadius: 4)],
          ),
        ),
        centerTitle: true,
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          setState(() {
            _currentPage = index;
          });
        },
        children: [
          _buildPhonePage(loc),
          _buildOtpPage(loc),
          _buildVoiceProfilePage(loc),
          _buildCraftTypePage(loc),
          _buildRegionPage(loc),
          _buildPhotoPage(loc),
          _buildGovtIDPage(loc),
        ],
      ),
    );
  }

  // --- 1. PHONE PAGE (HANDLOOM WORKSHOP + GOLDEN DUST SPARKS) ---
  Widget _buildPhonePage(AppLoc loc) {
    return InteractiveCraftBackground(
      imageUrl: 'https://images.unsplash.com/photo-1606744837616-56c9a5c6a6eb?auto=format&fit=crop&w=1200&q=80', // Handloom weaving
      interactivityType: InteractivityType.goldenSparks,
      accentColor: saffronGold,
      overlayGradients: const [
        Color(0xDD3E1400),
        Color(0xAA8C2B00),
        Color(0xF5140500),
      ],
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                  border: Border.all(color: saffronGold, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: saffronGold.withValues(alpha: 0.45),
                      blurRadius: 20,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: const Icon(Icons.phone_android_rounded, size: 48, color: saffronGold),
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.40),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: saffronGold.withValues(alpha: 0.5), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        // Sign In vs Sign Up Segmented Switch
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: saffronGold.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () => setState(() => _isSignInMode = true),
                                  borderRadius: BorderRadius.circular(26),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    decoration: BoxDecoration(
                                      color: _isSignInMode ? saffronGold : Colors.transparent,
                                      borderRadius: BorderRadius.circular(26),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      loc.o_signInLabel,
                                      style: TextStyle(
                                        color: _isSignInMode ? Colors.white : Colors.white70,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () => setState(() => _isSignInMode = false),
                                  borderRadius: BorderRadius.circular(26),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    decoration: BoxDecoration(
                                      color: !_isSignInMode ? saffronGold : Colors.transparent,
                                      borderRadius: BorderRadius.circular(26),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      loc.o_signUpLabel,
                                      style: TextStyle(
                                        color: !_isSignInMode ? Colors.white : Colors.white70,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        Text(
                          _isSignInMode
                              ? (loc.o_signInWithMobile)
                              : loc.phonePromptTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          loc.phonePromptSub,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: goldenYellow.withValues(alpha: 0.95),
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 22),
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            prefixText: '+91 ',
                            prefixStyle: const TextStyle(color: saffronGold, fontSize: 18, fontWeight: FontWeight.bold),
                            hintText: loc.phoneHint,
                            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                            counterText: '',
                            filled: true,
                            fillColor: Colors.black.withValues(alpha: 0.35),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: saffronGold.withValues(alpha: 0.6)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: saffronGold.withValues(alpha: 0.6)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: saffronGold, width: 2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Remember Me Checkbox
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              activeColor: saffronGold,
                              checkColor: Colors.white,
                              side: const BorderSide(color: saffronGold),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              onChanged: (val) {
                                if (val != null) setState(() => _rememberMe = val);
                              },
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _rememberMe = !_rememberMe),
                                child: Text(
                                  loc.o_rememberMeLabel,
                                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        ElevatedButton(
                          onPressed: () => _handleSendOtp(loc),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: saffronGold,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 52),
                            elevation: 6,
                            shadowColor: saffronGold.withValues(alpha: 0.6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                          ),
                          child: Text(
                            loc.sendOtpBtn,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 2. OTP PAGE (BRASS TEMPLE LOCKS + CONCENTRIC SECURITY RIPPLES) ---
  Widget _buildOtpPage(AppLoc loc) {
    return InteractiveCraftBackground(
      imageUrl: 'https://images.unsplash.com/photo-1579783902614-a3fb3927b675?auto=format&fit=crop&w=1200&q=80',
      interactivityType: InteractivityType.concentricRipples,
      accentColor: goldenYellow,
      overlayGradients: const [
        Color(0xDD3A1C00),
        Color(0xAA6E3B00),
        Color(0xF5180900),
      ],
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                  border: Border.all(color: goldenYellow, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: goldenYellow.withValues(alpha: 0.45),
                      blurRadius: 20,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: const Icon(Icons.security_rounded, size: 48, color: goldenYellow),
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.40),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: goldenYellow.withValues(alpha: 0.5), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Text(
                          loc.otpVerifyTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '+91 ${_phoneController.text} নম্বরে পাঠানো কোড লিখুন',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: goldenYellow.withValues(alpha: 0.95), fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: saffronGold.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: saffronGold.withValues(alpha: 0.4)),
                          ),
                          child: const Text(
                            '💡 ডেমো ওটিপি কোড: 123456 (Demo Code)',
                            style: TextStyle(color: goldenYellow, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                            6,
                            (index) => SizedBox(
                              width: 44,
                              child: TextField(
                                controller: _otpControllers[index],
                                focusNode: _otpFocusNodes[index],
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                maxLength: 1,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(1),
                                ],
                                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                onChanged: (val) {
                                  if (val.isNotEmpty && index < 5) {
                                    _otpFocusNodes[index + 1].requestFocus();
                                  } else if (val.isEmpty && index > 0) {
                                    _otpFocusNodes[index - 1].requestFocus();
                                  }
                                },
                                decoration: InputDecoration(
                                  counterText: '',
                                  filled: true,
                                  fillColor: Colors.black.withValues(alpha: 0.35),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: goldenYellow.withValues(alpha: 0.6)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: goldenYellow.withValues(alpha: 0.6)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: goldenYellow, width: 2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Resend OTP Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              loc.o_didNotReceiveCode,
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                            InkWell(
                              onTap: () => _handleSendOtp(loc),
                              child: const Text(
                                'পুনরায় পাঠান (Resend OTP)',
                                style: TextStyle(
                                  color: saffronGold,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        ElevatedButton(
                          onPressed: () => _handleVerifyOtp(loc),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: goldenYellow,
                            foregroundColor: Colors.black87,
                            minimumSize: const Size(double.infinity, 54),
                            elevation: 6,
                            shadowColor: goldenYellow.withValues(alpha: 0.6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                          ),
                          child: Text(
                            _isSignInMode
                                ? (loc.o_signInNowLabel)
                                : loc.verifyBtn,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 3. VOICE NAME SETUP (BELL SOUND CRAFT + HARMONIC SOUND WAVES) ---
  Widget _buildVoiceProfilePage(AppLoc loc) {
    return InteractiveCraftBackground(
      imageUrl: 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=1200&q=80', // Sound craft
      interactivityType: InteractivityType.soundWaves,
      accentColor: terracotta,
      overlayGradients: const [
        Color(0xDD3B0E00),
        Color(0xAA7A2400),
        Color(0xF5140400),
      ],
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.40),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: terracotta.withValues(alpha: 0.6), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Text(
                          loc.voiceNamePrompt,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          loc.voiceNameSub,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: goldenYellow.withValues(alpha: 0.95), fontSize: 13),
                        ),
                        const SizedBox(height: 36),
                        GestureDetector(
                          onTap: () {
                            _nameController.text = loc.o_rameshwariDeviName;
                            _showSuccessSnackBar('${loc.o_nameDetectedPrefix}${_nameController.text}');
                          },
                          child: Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: saffronGold,
                              boxShadow: [
                                BoxShadow(
                                  color: saffronGold.withValues(alpha: 0.55),
                                  blurRadius: 25,
                                  spreadRadius: 6,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.mic, size: 44, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 36),
                        TextField(
                          controller: _nameController,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            hintText: loc.fullNameHint,
                            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                            filled: true,
                            fillColor: Colors.black.withValues(alpha: 0.35),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: terracotta.withValues(alpha: 0.6)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: terracotta.withValues(alpha: 0.6)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () => _handleNameSubmit(loc),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: saffronGold,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 54),
                            elevation: 6,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                          ),
                          child: Text(
                            loc.continueBtn,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 4. CRAFT TYPE SELECTION (INDIAN TAPESTRY + SHIMMER DIAMONDS) ---
  Widget _buildCraftTypePage(AppLoc loc) {
    final crafts = [
      {'key': 'weaving', 'name': loc.craftWeaving, 'icon': '🧶'},
      {'key': 'pottery', 'name': loc.craftPottery, 'icon': '🏺'},
      {'key': 'jewelry', 'name': loc.craftJewelry, 'icon': '💍'},
      {'key': 'wood', 'name': loc.craftWood, 'icon': '🪵'},
      {'key': 'print', 'name': loc.craftPrint, 'icon': '🖌️'},
      {'key': 'metal', 'name': loc.craftMetal, 'icon': '⚒️'},
      {'key': 'painting', 'name': loc.craftPainting, 'icon': '🎨'},
      {'key': 'embroidery', 'name': loc.craftEmbroidery, 'icon': '🪡'},
      {'key': 'other', 'name': loc.craftOther, 'icon': '➕'},
    ];

    return InteractiveCraftBackground(
      imageUrl: 'https://images.unsplash.com/photo-1590736969955-71cc94801759?auto=format&fit=crop&w=1200&q=80', // Craft collage
      interactivityType: InteractivityType.craftTileShimmer,
      accentColor: saffronGold,
      overlayGradients: const [
        Color(0xDD351200),
        Color(0xAA6E2A00),
        Color(0xF5120400),
      ],
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.craftTypePrompt,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                loc.craftTypeSub,
                style: TextStyle(color: goldenYellow.withValues(alpha: 0.9), fontSize: 13),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: crafts.length,
                  itemBuilder: (context, index) {
                    final craft = crafts[index];
                    final key = craft['key']!;
                    final isSelected = _selectedCrafts.contains(key);

                    return InkWell(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedCrafts.remove(key);
                          } else {
                            _selectedCrafts.add(key);
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? saffronGold.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? saffronGold : Colors.white.withValues(alpha: 0.25),
                            width: isSelected ? 2.5 : 1,
                          ),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(craft['icon']!, style: const TextStyle(fontSize: 28)),
                            const SizedBox(height: 6),
                            Text(
                              craft['name']!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : goldenYellow,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              ElevatedButton(
                onPressed: () => _handleCraftSubmit(loc),
                style: ElevatedButton.styleFrom(
                  backgroundColor: saffronGold,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                child: Text(
                  loc.continueBtn,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  // --- 5. REGION PAGE (JAIPUR / GHATS HERITAGE + CARTOGRAPHIC COMPASS GRID) ---
  Widget _buildRegionPage(AppLoc loc) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    return InteractiveCraftBackground(
      imageUrl: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?auto=format&fit=crop&w=1200&q=80', // Heritage architecture
      interactivityType: InteractivityType.heritageGrid,
      accentColor: skyBlue,
      overlayGradients: const [
        Color(0xDD1A274E),
        Color(0xAA1C3B78),
        Color(0xF5081024),
      ],
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.regionPrompt,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                loc.regionSub,
                style: TextStyle(color: skyBlue.withValues(alpha: 0.9), fontSize: 13),
              ),
              const SizedBox(height: 20),
              Text(loc.stateLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.40),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: skyBlue.withValues(alpha: 0.6)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedState,
                    dropdownColor: const Color(0xFF09142C),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    isExpanded: true,
                    items: _states
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.nameEn,
                            child: Text(s.getLocalizedName(selectedLanguage)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedState = val;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _districtController,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: loc.districtVillageHint,
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.40),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: skyBlue.withValues(alpha: 0.6)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: skyBlue.withValues(alpha: 0.6)),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              ElevatedButton(
                onPressed: () => _handleRegionSubmit(loc),
                style: ElevatedButton.styleFrom(
                  backgroundColor: skyBlue,
                  foregroundColor: Colors.black87,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                child: Text(
                  loc.continueBtn,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 6. PHOTO PAGE (ARTISAN PORTRAIT + BOKEH APERTURE FOCUS) ---
  Widget _buildPhotoPage(AppLoc loc) {
    return InteractiveCraftBackground(
      imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=1200&q=80', // Artisan portrait
      interactivityType: InteractivityType.bokehAperture,
      accentColor: goldenYellow,
      overlayGradients: const [
        Color(0xDD3A1F0D),
        Color(0xAA6E3D1A),
        Color(0xF5180D05),
      ],
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    loc.photoPrompt,
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    loc.optionalBadge,
                    style: TextStyle(fontSize: 14, color: goldenYellow.withValues(alpha: 0.8)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                loc.photoSub,
                textAlign: TextAlign.center,
                style: TextStyle(color: goldenYellow.withValues(alpha: 0.9), fontSize: 13),
              ),
              const SizedBox(height: 28),
              Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                  border: Border.all(color: saffronGold, width: 2.5),
                ),
                child: const Icon(Icons.person, size: 68, color: Colors.white70),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.camera_alt, color: Colors.white),
                label: Text(loc.takePhotoBtn, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                onPressed: _nextPage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: terracotta,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: _nextPage,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: goldenYellow),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(loc.skipStepBtn, style: const TextStyle(color: goldenYellow, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 7. GOVT ID PAGE (SOVEREIGN SEAL + GUILLOCHE SECURITY RAYS) ---
  Widget _buildGovtIDPage(AppLoc loc) {
    return InteractiveCraftBackground(
      imageUrl: 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1200&q=80', // Brass medal / seal
      interactivityType: InteractivityType.sovereignSeal,
      accentColor: Colors.greenAccent,
      overlayGradients: const [
        Color(0xDD0D2E1A),
        Color(0xAA185430),
        Color(0xF505140B),
      ],
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    loc.govtCardPrompt,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    loc.optionalBadge,
                    style: TextStyle(fontSize: 13, color: Colors.greenAccent.withValues(alpha: 0.8)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                loc.govtCardSub,
                style: TextStyle(color: Colors.greenAccent.withValues(alpha: 0.9), fontSize: 13),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _govtIdController,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: loc.govtCardHint,
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.40),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.greenAccent.withValues(alpha: 0.6)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.greenAccent.withValues(alpha: 0.6)),
                  ),
                  prefixIcon: const Icon(Icons.verified_user_outlined, color: Colors.greenAccent),
                ),
              ),
              const SizedBox(height: 36),
              ElevatedButton(
                onPressed: _handleCompleteRegistration,
                style: ElevatedButton.styleFrom(
                  backgroundColor: forestGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                child: Text(
                  loc.completeRegBtn,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: TextButton(
                  onPressed: _handleCompleteRegistration,
                  child: const Text('বাদ দিন →', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
