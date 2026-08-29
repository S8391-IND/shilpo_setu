import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/core/services/auth_service.dart';
import 'package:shilpo_mitro/core/widgets/interactive_craft_background.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class BuyerAuthScreen extends ConsumerStatefulWidget {
  const BuyerAuthScreen({super.key});

  @override
  ConsumerState<BuyerAuthScreen> createState() => _BuyerAuthScreenState();
}

class _BuyerAuthScreenState extends ConsumerState<BuyerAuthScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isPhone = true;
  bool _isSignInMode = true;
  bool _rememberMe = true;

  final TextEditingController _contactController = TextEditingController();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  final TextEditingController _nameController = TextEditingController(text: 'Ananya Sharma');
  final TextEditingController _cityController = TextEditingController(text: 'Kolkata');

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
        _contactController.text = savedPhone;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _contactController.dispose();
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _otpFocusNodes) {
      f.dispose();
    }
    _nameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleSendOtp(AppLoc loc) {
    final rawContact = _contactController.text.trim();
    final phone = rawContact.replaceAll(RegExp(r'\D'), '');
    if (_isPhone && phone.length != 10) {
      _showError(loc.errEnterValidPhone);
      return;
    } else if (!_isPhone && (!rawContact.contains('@') || !rawContact.contains('.'))) {
      _showError(loc.o_buyerEmailError);
      return;
    }

    for (int i = 0; i < 6; i++) {
      _otpControllers[i].text = '${i + 1}';
    }
    _showSuccess(loc.otpSentSuccess);
    _nextPage();
  }

  Future<void> _handleVerifyOtp(AppLoc loc) async {
    final otp = _otpControllers.map((c) => c.text.trim()).join();
    if (otp.length != 6) {
      _showError(loc.errEnterOtp);
      return;
    }

    final rawContact = _contactController.text.trim();
    await _authService.loginWithOtp(
      phone: rawContact,
      otp: otp,
      role: 'buyer',
      rememberMe: _rememberMe,
      userName: _nameController.text,
    );

    _showSuccess(loc.o_otpVerifiedSuccess);

    if (_isSignInMode) {
      ref.read(authStateProvider.notifier).state = true;
      context.go('/buyer/home');
    } else {
      _nextPage();
    }
  }

  Future<void> _handleCompleteBuyerAuth(AppLoc loc) async {
    if (_nameController.text.trim().isEmpty) {
      _showError(loc.errEnterName);
      return;
    }

    final rawContact = _contactController.text.trim();
    await _authService.registerWithOtp(
      phone: rawContact,
      otp: '123456',
      role: 'buyer',
      name: _nameController.text,
      rememberMe: _rememberMe,
    );

    ref.read(authStateProvider.notifier).state = true;
    context.go('/buyer/home');
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFF070B18),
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
          loc.buyerAuthTitle(_currentPage + 1, 3),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (idx) => setState(() => _currentPage = idx),
        children: [
          _buildContactPage(loc),
          _buildOTPPage(loc),
          _buildProfilePage(loc),
        ],
      ),
    );
  }

  // --- 1. BUYER CONTACT PAGE (BOUTIQUE + BLUE STARLIGHT SPARKS) ---
  Widget _buildContactPage(AppLoc loc) {
    return InteractiveCraftBackground(
      imageUrl: 'https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?auto=format&fit=crop&w=1200&q=80',
      interactivityType: InteractivityType.goldenSparks,
      accentColor: skyBlue,
      overlayGradients: const [
        Color(0xDD0D1B48),
        Color(0xAA1A368A),
        Color(0xF5050B1E),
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
                  border: Border.all(color: skyBlue, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: skyBlue.withValues(alpha: 0.45),
                      blurRadius: 20,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: const Icon(Icons.shopping_bag_outlined, size: 48, color: skyBlue),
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
                      border: Border.all(color: skyBlue.withValues(alpha: 0.5), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        // Sign In / Sign Up Segmented Switch
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: skyBlue.withValues(alpha: 0.4)),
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
                                      color: _isSignInMode ? skyBlue : Colors.transparent,
                                      borderRadius: BorderRadius.circular(26),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      loc.o_signInLabel,
                                      style: TextStyle(
                                        color: _isSignInMode ? Colors.black87 : Colors.white70,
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
                                      color: !_isSignInMode ? skyBlue : Colors.transparent,
                                      borderRadius: BorderRadius.circular(26),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      loc.o_signUpLabel,
                                      style: TextStyle(
                                        color: !_isSignInMode ? Colors.black87 : Colors.white70,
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
                              ? (loc.o_signInBuyerLabel)
                              : loc.buyerAuthHeading,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          loc.phonePromptSub,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12.5),
                        ),
                        const SizedBox(height: 18),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ChoiceChip(
                              label: Text(loc.mobileTab),
                              selected: _isPhone,
                              selectedColor: skyBlue,
                              onSelected: (val) => setState(() => _isPhone = true),
                            ),
                            const SizedBox(width: 12),
                            ChoiceChip(
                              label: Text(loc.emailTab),
                              selected: !_isPhone,
                              selectedColor: skyBlue,
                              onSelected: (val) => setState(() => _isPhone = false),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _contactController,
                          keyboardType: _isPhone ? TextInputType.phone : TextInputType.emailAddress,
                          maxLength: _isPhone ? 10 : 50,
                          inputFormatters: _isPhone
                              ? [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ]
                              : [LengthLimitingTextInputFormatter(50)],
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            prefixText: _isPhone ? '+91 ' : null,
                            prefixStyle: const TextStyle(color: skyBlue, fontSize: 16, fontWeight: FontWeight.bold),
                            hintText: _isPhone ? loc.mobileHint : loc.emailHint,
                            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                            counterText: '',
                            filled: true,
                            fillColor: Colors.black.withValues(alpha: 0.35),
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
                        const SizedBox(height: 12),

                        // Remember Me Checkbox
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              activeColor: skyBlue,
                              checkColor: Colors.black87,
                              side: const BorderSide(color: skyBlue),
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
                            backgroundColor: skyBlue,
                            foregroundColor: Colors.black87,
                            minimumSize: const Size(double.infinity, 52),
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

  // --- 2. BUYER OTP PAGE (BRASS KEY & CHEST + CONCENTRIC SECURITY RIPPLES) ---
  Widget _buildOTPPage(AppLoc loc) {
    return InteractiveCraftBackground(
      imageUrl: 'https://images.unsplash.com/photo-1579783902614-a3fb3927b675?auto=format&fit=crop&w=1200&q=80',
      interactivityType: InteractivityType.concentricRipples,
      accentColor: Colors.tealAccent,
      overlayGradients: const [
        Color(0xDD092B28),
        Color(0xAA124D48),
        Color(0xF5041412),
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
                      border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.5), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Text(
                          loc.otpVerifyTitle,
                          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          loc.otpVerifySub,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.tealAccent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.4)),
                          ),
                          child: const Text(
                            '💡 ডেমো ওটিপি কোড: 123456 (Demo OTP)',
                            style: TextStyle(color: Colors.tealAccent, fontSize: 11, fontWeight: FontWeight.bold),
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
                                    borderSide: BorderSide(color: Colors.tealAccent.withValues(alpha: 0.6)),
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
                                'পুনরায় পাঠান (Resend)',
                                style: TextStyle(
                                  color: Colors.tealAccent,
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
                            backgroundColor: Colors.tealAccent,
                            foregroundColor: Colors.black87,
                            minimumSize: const Size(double.infinity, 54),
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

  // --- 3. BUYER PREFERENCES PAGE (CRAFT SHOWCASE + SHIMMER TILES) ---
  Widget _buildProfilePage(AppLoc loc) {
    return InteractiveCraftBackground(
      imageUrl: 'https://images.unsplash.com/photo-1590736969955-71cc94801759?auto=format&fit=crop&w=1200&q=80',
      interactivityType: InteractivityType.craftTileShimmer,
      accentColor: skyBlue,
      overlayGradients: const [
        Color(0xDD111F3E),
        Color(0xAA1C3B78),
        Color(0xF5060B18),
      ],
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: loc.fullNameHint,
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.40),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: skyBlue.withValues(alpha: 0.6))),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _cityController,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: loc.cityHint,
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.40),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: skyBlue.withValues(alpha: 0.6))),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                loc.preferredCrafts,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(label: Text(loc.craftWeaving), selected: true, onSelected: (_) {}),
                  FilterChip(label: Text(loc.craftPottery), selected: false, onSelected: (_) {}),
                  FilterChip(label: Text(loc.craftJewelry), selected: true, onSelected: (_) {}),
                  FilterChip(label: Text(loc.craftPainting), selected: false, onSelected: (_) {}),
                  FilterChip(label: Text(loc.craftWood), selected: false, onSelected: (_) {}),
                ],
              ),
              const SizedBox(height: 36),
              ElevatedButton(
                onPressed: () => _handleCompleteBuyerAuth(loc),
                style: ElevatedButton.styleFrom(
                  backgroundColor: skyBlue,
                  foregroundColor: Colors.black87,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                child: Text(
                  loc.discoverMarketBtn,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
