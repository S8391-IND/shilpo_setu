import 'package:flutter_riverpod/flutter_riverpod.dart';

final appLanguageProvider = StateProvider<String>((ref) => 'Bengali');

enum AppLang { bn, hi, en, ta, te, mr, gu, kn, od, pa }

class AppLoc {
  final String rawLanguage;
  late final AppLang lang;

  AppLoc(this.rawLanguage) {
    final lower = rawLanguage.toLowerCase();
    if (lower.contains('bengali') || lower == 'bn' || lower.contains('বাংলা')) {
      lang = AppLang.bn;
    } else if (lower.contains('hindi') || lower == 'hi' || lower.contains('हिन्दी')) {
      lang = AppLang.hi;
    } else if (lower.contains('tamil') || lower == 'ta' || lower.contains('தமிழ்')) {
      lang = AppLang.ta;
    } else if (lower.contains('telugu') || lower == 'te' || lower.contains('తెలుగు')) {
      lang = AppLang.te;
    } else if (lower.contains('marathi') || lower == 'mr' || lower.contains('मराठी')) {
      lang = AppLang.mr;
    } else if (lower.contains('gujarati') || lower == 'gu' || lower.contains('ગુજરાતી')) {
      lang = AppLang.gu;
    } else if (lower.contains('kannada') || lower == 'kn' || lower.contains('ಕನ್ನಡ')) {
      lang = AppLang.kn;
    } else if (lower.contains('odia') || lower == 'or' || lower.contains('od') || lower.contains('ଓଡ଼ିଆ')) {
      lang = AppLang.od;
    } else if (lower.contains('punjabi') || lower == 'pa' || lower.contains('ਪੰਜਾਬੀ')) {
      lang = AppLang.pa;
    } else {
      lang = AppLang.en;
    }
  }

  bool get isBengali => lang == AppLang.bn;
  bool get isHindi => lang == AppLang.hi;
  bool get isEnglish => lang == AppLang.en;

  String _t(String bnText, String enText) {
    return isBengali ? bnText : enText;
  }

  // --- GENERAL & COMMON STRINGS ---
  String get appTitle => _t('শিল্প মিত্র', 'Shilpo Mitro');
  String get tagline => _t('হাতের কাজ, দেশের গর্ব', 'Handmade Pride of India');
  String get continueBtn => _t('এগিয়ে যান ➔', 'Continue ➔');
  String get optionalBadge => _t('(ঐচ্ছিক)', '(Optional)');
  String get skipStepBtn => _t('এখনই না, পরে করব ➔', 'Skip for now ➔');
  String get voiceGuideAssistantTitle => _t('ভয়েস সহকারী', 'Voice Assistant');
  String get speakingIndicator => _t('বলছে...', 'Speaking...');
  String get tapSpeakerHint => _t('শুনতে স্পিকার আইকনে চাপুন', 'Tap speaker to hear guidance');
  String get listenAudioBtn => _t('শুনুন', 'Listen');
  String get stopAudioBtn => _t('থামান', 'Stop');
  String get greeting => _t('নমস্কার', 'Namaste');
  String get chooseLanguageTitle => _t('ভাষা নির্বাচন করুন', 'Choose Your Language');
  String get chooseLanguageSub => _t('আপনার পছন্দের ভাষা নির্বাচন করুন', 'Select your preferred language');
  String get verifyBtn => _t('যাচাই করুন', 'Verify');

  // --- NAVIGATION LABELS ---
  String get navDashboard => _t('ড্যাশবোর্ড', 'Dashboard');
  String get navProducts => _t('পণ্য', 'Products');
  String get navOrders => _t('অর্ডার', 'Orders');
  String get navMarket => _t('মার্কেট', 'Market');
  String get navExplore => _t('অন্বেষণ', 'Explore');
  String get navCart => _t('কার্ট', 'Cart');
  String get navHeritage => _t('ঐতিহ্য', 'Heritage');
  String get navCommunity => _t('সমাজ', 'Community');
  String get navProfile => _t('প্রোফাইল', 'Profile');

  // --- ONBOARDING & ROLE SELECT ---
  String get o_chooseYourRole => _t('আপনার ভূমিকা নির্বাচন করুন', 'Choose Your Role');
  String get o_areYouArtisanOrBuyer => _t('আপনি কি কারিগর নাকি হস্তশিল্প সংগ্রাহক?', 'Are you an artisan creator or a craft collector?');
  String get o_artisanMaker => _t('কারিগর ও শিল্পী', 'Artisan / Maker');
  String get o_buyerCollector => _t('ক্রেতা ও সংগ্রাহক', 'Buyer / Collector');
  String get iCreateTitle => _t('আমি তৈরি করি', 'I Create');
  String get iCreateSubtitle => _t('আপনার হাতের তৈরি ঐতিহ্যবাহী শিল্পকর্ম বিক্রি করুন সরাসরি ক্রেতাদের কাছে', 'Sell your handcrafted heritage art directly to buyers');
  String get iCreateAction => _t('কারিগর হিসেবে শুরু করুন ➔', 'Start as Artisan ➔');
  String get iBuyTitle => _t('আমি কিনব', 'I Buy');
  String get iBuySubtitle => _t('সরাসরি ভারতের প্রত্যন্ত অঞ্চলের শিল্পীদের কাছ থেকে খাঁটি হস্তশিল্প সংগ্রহ করুন', 'Discover authentic heritage crafts directly from rural artisans');
  String get iBuyAction => _t('সংগ্রাহক হিসেবে শুরু করুন ➔', 'Start as Collector ➔');
  String get sellerRoleTitle => _t('আমি কারিগর ও বিক্রেতা', 'I am an Artisan / Seller');
  String get sellerRoleSub => _t('হাতে তৈরি পণ্য সহজে বিক্রি করুন', 'Sell handmade products easily');
  String get sellerRoleBtn => _t('কারিগর হিসেবে প্রবেশ করুন', 'Enter as Seller');
  String get buyerRoleTitle => _t('আমি ক্রেতা ও সংগ্রাহক', 'I am a Buyer / Collector');
  String get buyerRoleSub => _t('খাঁটি ভারতীয় হস্তশিল্প কিনুন', 'Buy authentic Indian crafts');
  String get buyerRoleBtn => _t('ক্রেতা হিসেবে প্রবেশ করুন', 'Enter as Buyer');
  String get artisanBadge => _t('মাস্টার কারিগর 🏅', 'Master Artisan 🏅');

  // --- AUTH STRINGS ---
  String sellerAuthTitle(int page, int total) => _t('কারিগর রেজিস্ট্রেশন (ধাপ $page/$total)', 'Artisan Registration (Step $page/$total)');
  String buyerAuthTitle(int page, int total) => _t('ক্রেতা প্রোফাইল (ধাপ $page/$total)', 'Buyer Profile (Step $page/$total)');
  String get o_signInLabel => _t('লগইন (Sign In)', 'Sign In');
  String get o_signUpLabel => _t('নতুন অ্যাকাউন্ট (Sign Up)', 'New Account (Sign Up)');
  String get o_signInWithMobile => _t('নম্বর দিয়ে সরাসরি লগইন করুন', 'Sign In with Mobile');
  String get phonePromptTitle => _t('আপনার মোবাইল নম্বর লিখুন', 'Enter Your Mobile Number');
  String get phonePromptSub => _t('আমরা আপনার নম্বরে ৬ সংখ্যার একটি ওটিপি কোড পাঠাব', 'We will send a 6-digit OTP code to verify your phone number');
  String get phoneHint => _t('১০ সংখ্যার মোবাইল নম্বর (যেমন: 9876543210)', '10-digit mobile number (e.g. 9876543210)');
  String get o_rememberMeLabel => _t('আমাকে মনে রাখুন (Remember Me)', 'Remember Me');
  String get sendOtpBtn => _t('ওটিপি পাঠান ➔', 'Send OTP ➔');
  String get otpVerifyTitle => _t('ওটিপি কোড লিখুন', 'Enter Verification Code');
  String get otpVerifySub => _t('আপনার মোবাইল নম্বরে পাঠানো ৬ সংখ্যার কোডটি লিখুন', 'Enter the 6-digit code sent to your mobile');
  String get o_didNotReceiveCode => _t('কোড পাননি? ', "Didn't receive code? ");
  String get o_signInNowLabel => _t('সরাসরি লগইন করুন ➔', 'Sign In Now ➔');
  String get voiceNamePrompt => _t('আপনার নাম বলুন অথবা লিখুন', 'Speak or Type Your Full Name');
  String get voiceNameSub => _t('মাইক্রোফোন বাটনে চাপ দিয়ে স্পষ্ট করে আপনার পুরো নাম বলুন', 'Tap the mic button and speak your name clearly');
  String get o_rameshwariDeviName => _t('রামেশ্বরী দেবী', 'Rameshwari Devi');
  String get o_nameDetectedPrefix => _t('নাম শনাক্ত হয়েছে: ', 'Name detected: ');
  String get fullNameHint => _t('আপনার পুরো নাম (যেমন: রামেশ্বরী দেবী)', 'Full name (e.g. Rameshwari Devi)');
  String get craftTypePrompt => _t('আপনি কোন ধরনের শিল্পকর্ম তৈরি করেন?', 'What craft category do you create?');
  String get craftTypeSub => _t('আপনার সকল প্রধান হস্তশিল্প নির্বাচন করুন', 'Select all craft categories you specialize in');
  String get regionPrompt => _t('আপনার কাজের এলাকা ও অবস্থান', 'Your Craft Location & Workshop');
  String get regionSub => _t('আপনার রাজ্য ও জেলা নির্বাচন করুন যাতে ক্রেতারা আপনার অঞ্চলের শিল্প খুঁজে পায়', 'Select your state and district so buyers can discover your regional craft');
  String get stateLabel => _t('রাজ্য নির্বাচন করুন', 'Select State');
  String get districtVillageHint => _t('জেলা বা গ্রামের নাম (যেমন: বাঁকুড়া / বিষ্ণুপুর)', 'District or village name (e.g. Bankura / Bishnupur)');
  String get photoPrompt => _t('আপনার বা কর্মশালার ছবি যোগ করুন', 'Add Your Profile / Workshop Photo');
  String get photoSub => _t('একটি সুন্দর ছবি ক্রেতাদের মধ্যে আপনার হস্তশিল্পের প্রতি বিশ্বাস তৈরি করে', 'A personal photo builds trust with collectors and buyers');
  String get takePhotoBtn => _t('ক্যামেরা দিয়ে ছবি তুলুন', 'Take Photo with Camera');
  String get govtCardPrompt => _t('সরকারি কারিগর পরিচয়পত্র / উদ্যোগ আধার', 'Govt Artisan Card / Udyam ID');
  String get govtCardSub => _t('এটি বাধ্যতামূলক নয়, তবে এটি দিলে আপনার প্রোফাইলে নীল ভেরিফায়েড ব্যাজ যুক্ত হবে', 'Optional: Adds a verified master artisan badge to your profile');
  String get govtCardHint => _t('পরিচয়পত্র নম্বর (যেমন: IND-ART-2024-XXXX)', 'Card number (e.g. IND-ART-2024-XXXX)');
  String get completeRegBtn => _t('রেজিস্ট্রেশন সম্পন্ন করুন 🎉', 'Complete Registration 🎉');
  String get o_signInBuyerLabel => _t('সরাসরি ক্রেতা লগইন করুন', 'Buyer Direct Sign In');
  String get buyerAuthHeading => _t('লগইন অথবা অ্যাকাউন্ট তৈরি করুন', 'Sign In or Create Account');
  String get mobileTab => _t('মোবাইল নম্বর', 'Mobile Number');
  String get emailTab => _t('ইমেইল আইডি', 'Email Address');
  String get mobileHint => _t('১০ সংখ্যার মোবাইল নম্বর', '10-digit mobile number');
  String get emailHint => _t('আপনার ইমেইল আইডি (যেমন: user@gmail.com)', 'Email address (e.g. user@gmail.com)');
  String get cityHint => _t('শহর / এলাকা (যেমন: কলকাতা, মুম্বাই)', 'City / Area (e.g. Kolkata, Mumbai)');
  String get preferredCrafts => _t('আপনার পছন্দের হস্তশিল্প ক্যাটাগরি', 'Favorite Craft Categories');
  String get discoverMarketBtn => _t('বাজারে প্রবেশ করুন ➔', 'Enter Marketplace ➔');

  // --- SNACKBAR & VALIDATION ERRORS ---
  String get errEnterValidPhone => _t('সঠিক ১০ সংখ্যার মোবাইল নম্বর লিখুন', 'Please enter a valid 10-digit mobile number');
  String get o_buyerEmailError => _t('সঠিক ইমেইল ঠিকানা লিখুন', 'Please enter a valid email address');
  String get otpSentSuccess => _t('আপনার মোবাইলে ওটিপি পাঠানো হয়েছে!', 'OTP sent to your mobile number!');
  String get errEnterOtp => _t('অনুগ্রহ করে ৬ সংখ্যার ওটিপি কোড লিখুন', 'Please enter the 6-digit OTP code');
  String get o_otpVerifiedSuccess => _t('ওটিপি সফলভাবে যাচাই হয়েছে!', 'OTP verified successfully!');
  String get errEnterName => _t('অনুগ্রহ করে আপনার পুরো নাম লিখুন', 'Please enter your name');
  String get errSelectCraft => _t('কমপক্ষে একটি হস্তশিল্প নির্বাচন করুন', 'Please select at least one craft');
  String get errEnterDistrict => _t('আপনার জেলা বা গ্রামের নাম লিখুন', 'Please enter your district or village');

  // --- CRAFT CATEGORY NAMES ---
  String get craftWeaving => _t('তাঁত ও টেক্সটাইল 🧶', 'Handloom & Weaving 🧶');
  String get craftPottery => _t('পোড়ামাটি ও মৃৎশিল্প 🏺', 'Terracotta & Pottery 🏺');
  String get craftJewelry => _t('ঐতিহ্যবাহী গয়না 💍', 'Heritage Jewelry 💍');
  String get craftWood => _t('কাঠের কাজ 🪵', 'Wood Carving 🪵');
  String get craftPrint => _t('ব্লক প্রিন্টিং 🖌️', 'Block Printing 🖌️');
  String get craftMetal => _t('ধাতব ঢালাই ও ডোকরা ⚒️', 'Dhokra & Metalwork ⚒️');
  String get craftPainting => _t('পটচিত্র ও লোকচিত্র 🎨', 'Folk Painting 🎨');
  String get craftEmbroidery => _t('নকশী কাঁথা ও সূঁচিশিল্প 🪡', 'Kantha & Embroidery 🪡');
  String get craftOther => _t('অন্যান্য শিল্প ➕', 'Other Crafts ➕');

  // --- SELLER DASHBOARD ---
  String get totalEarnings => _t('মোট আয়', 'Total Earnings');
  String get totalEarningsVal => _t('₹৪৫,২০০', '₹45,200');
  String get earningsGrowth => _t('+১২% এই মাসে বৃদ্ধি', '+12% this month');
  String get activeProducts => _t('সক্রিয় পণ্য', 'Active Products');
  String get activeProductsVal => _t('১৫ টি', '15 Items');
  String get ratingSubtitle => _t('৪.৮ ⭐ (৪২ টি রিভিউ)', '4.8 ⭐ (42 Reviews)');
  String get newOrders => _t('নতুন অর্ডার', 'New Orders');
  String get newOrdersVal => _t('৩ টি নতুন', '3 New');
  String get customOrdersSubtitle => _t('২ টি কাস্টম রিকোয়েস্ট', '2 Custom Requests');
  String get leaderboardRank => _t('লিডারবোর্ড র‍্যাঙ্ক', 'Leaderboard Rank');
  String get leaderboardRankVal => _t('#৪ রাজ্য র‍্যাঙ্ক', '#4 State Rank');
  String get prizeVal => _t('মাস্টার কারিগর ব্যাজ', 'Master Artisan Badge');
  String get launchStudio => _t('এআই স্টুডিও শুরু করুন', 'Launch AI Studio');
  String get launchStudioSub => _t('ছবি তুলুন ও ভয়েস দিয়ে ৩ মিনিটে পণ্য আপলোড করুন', 'Take photos & upload listings in 3 minutes');
  String get aiTipTitle => _t('এআই দৈনিক পরামর্শ', 'AI Tip of the Day');
  String get aiTipBody => _t('উজ্জ্বল প্রাকৃতিক আলোয় ছবি তুললে পণ্যের বিক্রি ৩ গুণ বৃদ্ধি পায়।', 'Photos taken in natural daylight receive 3x more buyer interest.');
  String get crafterAcademyTitle => _t('কারিগর একাডেমি: নতুন কোর্স', 'Crafter Academy: New Course');
  String get crafterAcademySub => _t('পণ্য প্যাকেজিং ও আধুনিক মার্কেটিং শিখুন ৩ মিনিটে', 'Learn smart packaging & marketing in 3 minutes');
  String get quickActionProducts => _t('আমার পণ্য', 'My Products');
  String get quickActionOrders => _t('অর্ডারসমূহ', 'Orders');
  String get quickActionChat => _t('বার্তালাপ', 'Messages');
  String get quickActionHeritage => _t('ঐতিহ্য', 'Heritage');
  String get s_recentOrders => _t('সাম্প্রতিক অর্ডারসমূহ', 'Recent Orders');
  String get s_viewAllBtn => _t('সব দেখুন ➔', 'View All ➔');
  String get s_dateToday => _t('আজ, দুপুর ২:৩০', 'Today, 2:30 PM');
  String get s_dateYesterday => _t('গতকাল', 'Yesterday');
  String get s_dateAug12 => _t('১২ আগস্ট', '12 Aug');
  String get earnings7DaysTitle => _t('গত ৭ দিনের বিক্রির হিসাব (₹)', 'Past 7 Days Earnings (₹)');

  // --- AI STUDIO: CAMERA & ENHANCE ---
  String get studioStep1 => _t('ধাপ ১: ছবি তুলুন', 'Step 1: Photo');
  String get studioStep2 => _t('ধাপ ২: ভয়েস বিবরণ', 'Step 2: Voice');
  String get studioStep3 => _t('ধাপ ৩: মূল্য নির্ধারণ', 'Step 3: Pricing');
  String get s_cameraStudioTitle => _t('এআই প্রোডাক্ট ফটোগ্রাফি স্টুডিও', 'AI Product Photography Studio');
  String get s_cameraInstruction => _t('পণ্যটি ফ্রেমের মাঝখানে রাখুন এবং বোতাম টিপুন', 'Place your craft inside the frame and tap the camera button');
  String get s_selectStudioBg => _t('স্টুডিও ব্যাকগ্রাউন্ড নির্বাচন করুন', 'Select Studio Background');
  String get s_retakeBtn => _t('আবার ছবি তুলুন', 'Retake Photo');
  String get s_nextVoiceDetailsBtn => _t('পরবর্তী: ভয়েস বিবরণী ➔', 'Next: Voice Details ➔');
  String get s_originalPic => _t('আসল ছবি', 'Original Photo');
  String get s_studioHd => _t('এআই স্টুডিও ছবি', 'AI Studio HD');
  String get s_sliderInstruction => _t('পার্থক্য দেখতে দাগটি ডানে-বামে টানুন', 'Drag slider left/right to compare before and after');
  String get s_studioEngine => _t('এআই স্টুডিও ইঞ্জিন সক্রিয়', 'AI Studio Engine Active');
  String get s_step1 => _t('ছবির আলো ও স্পষ্টতা বৃদ্ধি করা হচ্ছে...', 'Enhancing lighting & clarity...');
  String get s_step2 => _t('কাজের জায়গা সরিয়ে ব্যাকগ্রাউন্ড পরিষ্কার করা হচ্ছে...', 'Removing workshop background...');
  String get s_step3 => _t('প্রাকৃতিক আলোর ছায়া তৈরি করা হচ্ছে...', 'Generating soft grounding shadow...');
  String get s_step4 => _t('পেশাদার স্টুডিও ব্যাকড্রপ যোগ করা হচ্ছে...', 'Applying professional studio backdrop...');
  String get s_generatingPhoto => _t('✨ এআই আপনার পণ্যের ছবি সুন্দর করছে...', '✨ AI is enhancing your product photo...');

  // --- AI STUDIO: VOICE RECORD ---
  String get s_langKey => _t('bn', 'en');
  String questionCounter(int current, int total) => _t('প্রশ্ন $current/$total', 'Question $current/$total');
  String get s_tapToHear => _t('শুনতে চাপুন', 'Tap to hear');
  String get s_recordingFromMic => _t('রেকর্ডিং হচ্ছে...', 'Recording from mic...');
  String get s_transcribedDetails => _t('আপনার বলা বিবরণ এআই শুনছে', 'AI is listening to your spoken words');
  String get s_tapMicToAnswer => _t('উত্তর দিতে মাইকে চাপুন', 'Tap mic to speak your answer');
  String get s_tapToFinish => _t('রেকর্ডিং শেষ করুন ➔', 'Finish Recording ➔');
  String get s_tapMicToSpeak => _t('রেকর্ড করতে মাইকে চাপুন', 'Tap mic to start recording');
  String get voicePrompt1 => _t('এটি কী ধরনের পণ্য?', 'What is this product?');
  String get voicePrompt2 => _t('কী কী উপাদান দিয়ে তৈরি?', 'What materials did you use?');
  String get voicePrompt3 => _t('তৈরি করতে কত সময় লেগেছে?', 'How long did it take to make?');
  String get voicePrompt4 => _t('এর বিশেষ কোনো বৈশিষ্ট্য আছে কি?', 'Any special features or story?');
  String get doneRecordingBtn => _t('রেকর্ডিং শেষ করুন ➔', 'Done Recording ➔');

  // --- AI STUDIO: LISTING PREVIEW ---
  String get s_readFullListingText => _t('বাঁকুড়ার ঐতিহ্যবাহী মাটির ঘোড়া। খাঁটি নদীর পলিমাটি দিয়ে হাতে তৈরি। প্রাকৃতিক রোদে শুকিয়ে কাঠকয়লার আগুনে পোড়ানো হয়েছে। দাম নির্ধারণ করা হয়েছে সাড়ে চারশত টাকা।', 'Authentic Bankura Terracotta Horse handcrafted from pure river clay, naturally dried and wood-fired.');
  String get listingPreviewTitle => _t('এআই ক্যাটালগ বিবরণী', 'AI Listing Preview');
  String get listingTitleLabel => _t('পণ্যের শিরোনাম', 'Product Title');
  String get listingDescLabel => _t('পণ্যের বিবরণ', 'Product Description');
  String get heritageContextLabel => _t('ঐতিহ্যের প্রেক্ষাপট', 'Heritage Context');
  String get sampleProductTitle => _t('বাঁকুড়ার ঐতিহ্যবাহী টেরাকোটা ঘোড়া', 'Bankura Handcrafted Terracotta Horse');
  String get sampleTag1 => _t('পোড়ামাটির শিল্প', 'Terracotta');
  String get sampleTag2 => _t('বাঁকুড়া ঐতিহ্য', 'Bankura Heritage');
  String get sampleTag3 => _t('জিআই সার্টিফায়েড', 'GI Certified');
  String get sampleProductDesc => _t('বাঁকুড়ার পাঁচমুড়ার শতাব্দী প্রাচীন ঐতিহ্যে তৈরি পোড়ামাটির প্রতীকী ঘোড়া। প্রতিটি রেখা নিপুণ হাতের কারুকাজে খোদাই করা হয়েছে। বসার ঘর বা শোকেসের শোভা বাড়াতে এটি অতুলনীয়।', 'Handcrafted by master artisans of Panchmura, Bankura using centuries-old terracotta techniques.');
  String get sampleHeritageHistory => _t('বাঁকুড়ার টেরাকোটা ঘোড়া পশ্চিমবঙ্গের অন্যতম প্রাচীন হস্তশিল্প যা ভারতীয় লোকশিল্পের বিশ্বমঞ্চে প্রতিনিধিত্ব করে।', 'The Bankura horse is a world-renowned symbol of Indian folk craftsmanship.');
  String get s_readFullDescriptionBtn => _t('সম্পূর্ণ বিবরণ শুনুন', 'Listen to Full Description');
  String get approveToPricingBtn => _t('অনুমোদন ও মূল্য নির্ধারণ ➔', 'Approve & Go to Pricing ➔');

  // --- AI STUDIO: PRICING ---
  String get fairPriceHeading => _t('ন্যায্য বাজার মূল্য', 'Fair Market Price');
  String get fairPriceSub => _t('এআই হস্তশিল্প বাজার দর বিশ্লেষণ করে প্রস্তাবিত মূল্য তৈরি করেছে', 'AI analyzed craft market demand to suggest the best price');
  String get costBreakdownTitle => _t('খরচ ও লাভের হিসাব', 'Cost & Profit Breakdown');
  String get materialCostLabel => _t('কাঁচামালের খরচ', 'Raw Materials Cost');
  String get materialVal => _t('₹১৪০', '₹140');
  String get laborCostLabel => _t('শ্রম ও নিপুণতা', 'Labor & Artistry');
  String get laborVal => _t('₹২০০', '₹200');
  String get packagingCostLabel => _t('প্যাকেজিং ও বক্সিং', 'Packaging & Box');
  String get packagingVal => _t('₹৩০', '₹30');
  String get platformFeeLabel => _t('শিল্প মিত্র ফি (০%)', 'Shilpo Mitro Fee (0%)');
  String get platformVal => _t('₹০ (ফ্রি)', '₹0 (Free)');
  String get netProfitLabel => _t('আপনার লাভ (৮০%)', 'Your Direct Profit (80%)');
  String get profitVal => _t('₹৮০', '₹80');
  String get s_marketPriceComparison => _t('বাজার দর তুলনা', 'Market Price Comparison');
  String get s_high => _t('বেশি দাম', 'High');
  String get s_avg => _t('গড় দাম', 'Average');
  String get s_localBoutique => _t('স্থানীয় বুটিক দোকান', 'Local Boutique');
  String get s_govtEmporium => _t('সরকারি হস্তশিল্প মেলা', 'Govt Craft Fair');
  String get s_setFinalPrice => _t('চূড়ান্ত বিক্রয় মূল্য নির্ধারণ করুন', 'Set Your Final Selling Price');
  String get sliderHelperText => _t('ন্যায্য মূল্যের সীমায় থাকলে পণ্য দ্রুত বিক্রি হয়', 'Setting a fair market price helps products sell 3x faster');
  String get publishLiveBtn => _t('পণ্য লাইভ প্রকাশ করুন 🎉', 'Publish Product Live 🎉');
  String get congratsDialogTitle => _t('অভিনন্দন!', 'Congratulations!');
  String congratsDialogBody(dynamic price) => _t('আপনার পণ্যটি সফলভাবে শিল্প মিত্র বাজারে প্রকাশিত হয়েছে। মূল্য: ₹$price', 'Your product is now live on Shilpo Mitro marketplace at ₹$price!');
  String get viewProductsBtn => _t('আমার পণ্যসমূহ দেখুন ➔', 'View My Products ➔');

  // --- PRODUCTS SCREEN ---
  String get myProductsTitle => _t('আমার পণ্য তালিকা', 'My Products');
  String get tabAll => _t('সব', 'All');
  String get tabPublished => _t('লাইভ', 'Live');
  String get tabDraft => _t('ড্রাফট', 'Draft');
  String get tabSold => _t('বিক্রি হয়েছে', 'Sold');
  String get addNewBtn => _t('+ নতুন পণ্য যোগ করুন', '+ Add New Product');
  String get productTerracottaVase => _t('টেরাকোটার ফুলদানি', 'Terracotta Decorative Vase');
  String get productWoodenElephant => _t('কাঠের খোদাই করা হাতি', 'Carved Wooden Elephant');
  String get productHandwovenSaree => _t('হাতে বোনা বালুচরি শাড়ি', 'Handwoven Baluchari Saree');
  String get noProductsFound => _t('কোনো পণ্য পাওয়া যায়নি', 'No products found');
  String get s_productDetailVoiceMessage => _t('এটি আপনার পণ্যের বিস্তারিত পেজ। ক্রেতারা আপনার পণ্যটি যেভাবে দেখবেন তা এখানে প্রদর্শিত হচ্ছে।', 'This is your product detail view as seen by buyers.');
  String get s_studioPicChip => _t('✨ স্টুডিও ছবি', '✨ Studio Photo');
  String get s_normalPicChip => _t('সাধারণ ছবি', 'Original Photo');
  String get s_compareChip => _t('তুলনা করুন', 'Compare');
  String get s_stockAvailable => _t('স্টক আছে (৫ টি তৈরি)', 'In Stock (5 Available)');
  String get s_statViews => _t('জন দেখেছেন', 'Views');
  String get s_statLikes => _t('পছন্দ করেছেন', 'Likes');
  String get s_statInquiries => _t('অনুসন্ধান', 'Inquiries');

  // --- ORDERS SCREEN ---
  String get ordersScreenTitle => _t('অর্ডার ব্যবস্থাপনা', 'Order Management');
  String get tabNew => _t('নতুন', 'New');
  String get tabProcessing => _t('তৈরি হচ্ছে', 'Processing');
  String get tabShipped => _t('পাঠানো হয়েছে', 'Shipped');
  String get tabDelivered => _t('পৌঁছেছে', 'Delivered');
  String get noOrdersFound => _t('কোনো অর্ডার নেই', 'No orders in this tab');
  String buyerLabel(String name) => _t('ক্রেতা: $name', 'Buyer: $name');
  String orderDetailTitle(String id) => _t('অর্ডার #$id', 'Order #$id');
  String get orderDetailVoiceGuidance => _t('অর্ডারের বিস্তারিত তথ্য। ক্রেতা পেমেন্ট সম্পন্ন করেছেন। আপনি পণ্যটি প্যাক করে পাঠিয়ে দিন।', 'Order details: Buyer has paid. Please pack and ship the item.');
  String quantityTotalLabel(int qty, String total) => _t('পরিমাণ: $qty টি | মোট: $total', 'Quantity: $qty | Total: $total');
  String get productImageryTitle => _t('পণ্যের ছবি যাচাইকরণ', 'Product Image Verification');
  String get aiVerifiedBadge => _t('এআই কোয়ালিটি ভেরিফায়েড', 'AI Quality Verified');
  String get studioPicBtn => _t('✨ স্টুডিও ছবি', '✨ Studio HD');
  String get normalPicBtn => _t('আসল ছবি', 'Raw Photo');
  String get compareBtn => _t('তুলনা', 'Compare');
  String get rawPicFootnote => _t('কারিগর ওয়ার্কশপ থেকে তোলা মূল ছবি', 'Original raw photo from artisan workshop');
  String get studioPicFootnote => _t('এআই স্টুডিও দ্বারা ব্যাকগ্রাউন্ড ও আলো পরিমার্জিত', 'Studio lighting and clean backdrop enhanced by AI');
  String get compareFootnote => _t('পার্থক্য দেখতে দাগটি ডানে-বামে টানুন', 'Drag slider left/right to inspect enhancement');
  String get deliveryStatusTitle => _t('ডেলিভারি স্ট্যাটাস ট্র্যাকিং', 'Delivery Status Timeline');
  String get buyerInfoTitle => _t('ক্রেতার তথ্য ও ডেলিভারি ঠিকানা', 'Buyer & Delivery Address');
  String get declineBtn => _t('বাতিল করুন', 'Decline');
  String get acceptOrderBtn => _t('অর্ডার গ্রহণ করুন ✓', 'Accept Order ✓');
  String get orderAcceptedToast => _t('অর্ডার সফলভাবে গ্রহণ করা হয়েছে!', 'Order accepted successfully!');

  // --- BUYER HOME & ORDERS ---
  String get shilpoMitroMarketplace => _t('শিল্প মিত্র মার্কেটপ্লেস', 'Shilpo Mitro Marketplace');
  String get exploreByCategory => _t('ক্যাটাগরি অনুযায়ী খুঁজুন', 'Shop by Craft Category');
  String get featuredMasterArtisans => _t('গুণী ও প্রবীণ কারিগরবৃন্দ', 'Featured Master Artisans');
  String get trendingHandmadeCrafts => _t('জনপ্রিয় হস্তশিল্প সম্ভার', 'Trending Handmade Crafts');
  String get requestCustomCraftAction => _t('কাস্টম শিল্পের আবেদন করুন ➔', 'Request Custom Craft ➔');
  String get myOrdersTitle => _t('আমার অর্ডারসমূহ', 'My Orders');
  String get activeTab => _t('চলমান', 'Active');
  String get deliveredTab => _t('ডেলিভার্ড', 'Delivered');
  String get cancelledTab => _t('বাতিল', 'Cancelled');
  String get activeOrderItem1 => _t('টেরাকোটা মাটির ফুলদানি', 'Handmade Terracotta Flower Vase');
  String get activeOrderStatus1 => _t('কুরিয়ারে পাঠানো হয়েছে', 'In Transit');
  String get activeOrderExpected1 => _t('সম্ভাব্য ডেলিভারি: আগামীকাল', 'Expected: Tomorrow');
  String get activeOrderItem2 => _t('ডোকরা পিতলের গণেশ মূর্তি', 'Dhokra Brass Ganesha Figurine');
  String get activeOrderStatus2 => _t('প্যাকিং সম্পন্ন', 'Packed & Ready');
  String get activeOrderExpected2 => _t('সম্ভাব্য ডেলিভারি: ৩ দিন পর', 'Expected: In 3 Days');
  String get deliveredOrderItem1 => _t('হাতে বোনা বিষ্ণুপুরি রেশম উত্তরীয়', 'Handwoven Bishnupuri Silk Scarf');
  String get deliveredOrderStatus1 => _t('সফলভাবে ডেলিভারি হয়েছে', 'Delivered Successfully');
  String get noCancelledOrders => _t('কোনো বাতিল অর্ডার নেই', 'No cancelled orders');
  String get trackOrderBtn => _t('ট্র্যাক করুন ➔', 'Track Order ➔');
  String get viewDetailsBtn => _t('বিস্তারিত দেখুন', 'View Details');
  String get liveOrderTrackingTitle => _t('লাইভ অর্ডার ট্র্যাকিং', 'Live Order Tracking');
  String get estDeliveryTracking => _t('সম্ভাব্য ডেলিভারি: আগামীকাল বিকাল ৫:০০', 'Estimated Delivery: Tomorrow, 5:00 PM');
  String get shipmentTimeline => _t('শিপমেন্ট টাইমলাইন', 'Shipment Timeline');
  String get chatWithArtisanTracking => _t('কারিগরের সাথে চ্যাট করুন', 'Chat with Artisan');
  String get downloadInvoice => _t('রসিদ ডাউনলোড করুন', 'Download Invoice');

  // --- CUSTOM ORDERS ---
  String get provideCraftReq => _t('অনুগ্রহ করে আপনার চাহিদার বিবরণ দিন', 'Please provide your craft requirements');
  String get customReqSuccess => _t('আপনার কাস্টম রিকোয়েস্ট সফলভাবে পোস্ট হয়েছে!', 'Custom order posted successfully!');
  String get requestCustomCraftTitle => _t('কাস্টম হস্তশিল্পের আবেদন', 'Request Custom Craft');
  String get step1ChooseCraft => _t('ধাপ ১: হস্তশিল্পের ধরন নির্বাচন করুন', 'Step 1: Choose Craft Category');
  String get step2DescribeReq => _t('ধাপ ২: আপনার পছন্দের বিবরণ দিন', 'Step 2: Describe Your Requirements');
  String get voiceInputLabel => _t('ভয়েস ইনপুট', 'Voice Input');
  String get customOrderHint => _t('রং, সাইজ, উপাদান ও ডিজাইনের বিশেষ কোনো নির্দেশনা থাকলে লিখুন...', 'Specify colors, size, material or custom design requirements...');
  String get step3RefImage => _t('ধাপ ৩: রেফারেন্স ছবি আপলোড করুন', 'Step 3: Upload Reference Images');
  String get step4Budget => _t('ধাপ ৪: আপনার বাজেট নির্ধারণ করুন (₹)', 'Step 4: Set Your Budget Range (₹)');
  String get minBudget => _t('সর্বনিম্ন বাজেট', 'Min Budget');
  String get maxBudget => _t('সর্বোচ্চ বাজেট', 'Max Budget');
  String get postCustomReqBtn => _t('কাস্টম রিকোয়েস্ট পোস্ট করুন ➔', 'Post Custom Request ➔');
  String get matchingArtisansHint => _t('অভিজ্ঞ কারিগররা আপনার রিকোয়েস্ট দেখে মূল্য প্রস্তাব পাঠাবেন', 'Matching master artisans will review your request and send bids');
  String get artisanBidsTitle => _t('কারিগরদের পাঠানো প্রস্তাব (Bids)', 'Artisan Offers & Bids');
  String get chatNegotiate => _t('চ্যাট ও দরদাম', 'Chat & Discuss');
  String get acceptBidBtn => _t('প্রস্তাব গ্রহণ করুন ✓', 'Accept Offer ✓');

  // --- CHAT & HERITAGE ---
  String get messagesScreenTitle => _t('বার্তালাপ ও ইনকোয়ারি', 'Messages & Inquiries');
  String get liveTranslationBanner => _t('ক্রেতারা যে ভাষাতেই লিখুন, আপনি আপনার মাতৃভাষায় শুনবেন ও উত্তর দেবেন', 'All incoming inquiries are auto-translated to your preferred language');
  String get searchBuyerOrCraftHint => _t('ক্রেতা বা পণ্যের নাম খুঁজুন...', 'Search buyer or craft inquiries...');
  String get allMessagesTab => _t('সকল বার্তা', 'All Messages');
  String get customOrdersTab => _t('কাস্টম অর্ডার', 'Custom Orders');
  String get unreadTab => _t('অপঠিত', 'Unread');
  String get searchNoResults => _t('কোনো বার্তা খুঁজে পাওয়া যায়নি', 'No messages found');
  String get o_indiaCraftHeritageTitle => _t('ভারতের হস্তশিল্প ঐতিহ্য', 'India Craft Heritage');
  String get o_featuredHeritageTitle => _t('ঐতিহ্যের গল্প', 'Heritage Spotlight');
  String get o_baluchariJamdaniHeroTitle => _t('বালুচরি ও জামদানি: সুতোর কাব্য', 'Baluchari & Jamdani: Woven Poetry');
  String get o_baluchariJamdaniHeroSub => _t('বাংলার রাজকীয় তাঁতের ইতিহাস ও শিল্পীদের জীবনকাহিনী', 'Royal history of Bengal handlooms & master weavers');
  String get o_allCraftsCategory => _t('সকল ঐতিহ্য', 'All Crafts');
  String get o_textilesCategory => _t('তাঁতশিল্প', 'Textiles');
  String get o_potteryCategory => _t('মৃৎশিল্প', 'Pottery');
  String get o_metalworkCategory => _t('ধাতুশিল্প', 'Metalwork');
  String get o_paintingCategory => _t('চিত্রশিল্প', 'Painting');
  String get o_woodworkCategory => _t('দারুশিল্প', 'Woodwork');
  String get o_readHistoryBtn => _t('ইতিহাস পড়ুন ➔', 'Read Heritage Story ➔');
  String get o_baluchariSilkHeritage => _t('বালুচরি সিল্কের রাজকীয় ইতিহাস', 'Baluchari Silk Royal Heritage');
  String get o_historyRoyalLineage => _t('মুর্শিদাবাদের নবাবদের পৃষ্ঠপোষকতায় শুরু হওয়া বালুচরি শাড়ির আঁচলে মহাভারত ও রামায়ণের পৌরাণিক দৃশ্য রেশম সুতোয় ফুটিয়ে তোলা হয়।', 'Originating in Bengal with royal patronage, Baluchari weaves mythological tales onto pure silk.');
  String get o_craftingProcessTitle => _t('তৈরির ঐতিহ্যবাহী পদ্ধতি', 'Traditional Crafting Process');
  String get o_step1Title => _t('১. খাঁটি রেশম সুতো প্রস্তুতকরণ', '1. Raw Silk Extraction & Reeling');
  String get o_step1Desc => _t('মালবেরি রেশম গুটি থেকে সূক্ষ্ম সুতো তৈরি করে প্রাকৃতিক রঙ্গে রাঙানো হয়।', 'Finest mulberry cocoons are spun into threads and dyed with natural colors.');
  String get o_step2Title => _t('২. নকশার গ্রাফ তৈরি (জালা)', '2. Jala Master Punch Graph Design');
  String get o_step2Desc => _t('কাগজের গ্রাফে পৌরাণিক চরিত্রের নিখুঁত প্রতিচ্ছবি খোদাই করা হয়।', 'Mythological stories are mapped onto punch cards for the loom.');
  String get o_step3Title => _t('৩. হস্তচালিত তাঁতে বুনন', '3. Handloom Weaving on Traditional Looms');
  String get o_step3Desc => _t('দুইজন দক্ষ কারিগরের ১ মাসের পরিশ্রমে একটি বালুচরি শাড়ি পূর্ণতা পায়।', 'Two master artisans weave continuously for a month to complete one saree.');

  // --- COMMUNITY & PROFILE ---
  String get communityCircleTitle => _t('কারিগর সমাজ ও সংঘ', 'Artisan Community Circle');
  String get tabFeed => _t('ফিড', 'Community Feed');
  String get tabMyGroups => _t('আমার সংঘ', 'My Guilds');
  String get tabMentorship => _t('পরামর্শ ও শিক্ষা', 'Mentorship');
  String get createPostBtn => _t('+ নতুন পোস্ট লিখুন', '+ Create Post');
  String get o_guildsCollectives => _t('কারিগর সমবায় ও স্থানীয় সংঘ', 'Artisan Guilds & Collectives');
  String get o_directMentorship => _t('প্রবীণ ও গুণী শিল্পীদের সাথে সরাসরি যোগাযোগ', 'Direct Mentorship with Master Craftspersons');
  String get profileTitle => _t('কারিগর প্রোফাইল', 'Artisan Profile');
  String get artisanNameSample => _t('রামেশ্বরী দেবী', 'Rameshwari Devi');
  String get artisanLocationSample => _t('বিষ্ণুপুর, বাঁকুড়া | মাস্টার কারিগর 🏅', 'Bishnupur, Bankura | Master Artisan 🏅');
  String get statProductsLabel => _t('পণ্য তালিকা', 'Products');
  String get statOrdersLabel => _t('অর্ডার সম্পন্ন', 'Orders Done');
  String get statRatingLabel => _t('গ্রাহক রেটিং', 'Buyer Rating');
  String get menuChangeLanguage => _t('ভাষা পরিবর্তন করুন', 'Change Language');
  String get menuNotifications => _t('বিজ্ঞপ্তি ও নোটিফিকেশন', 'Notifications');
  String get menuLeaderboard => _t('রাজ্য কারিগর লিডারবোর্ড', 'State Artisan Leaderboard');
  String get menuLogout => _t('লগআউট করুন', 'Logout');

  // --- B2B & MULTI-CHANNEL MARKETPLACE SYNDICATION ---
  String get multiChannelSyndicationTitle => _t('১-ক্লিকে বহু-মার্কেটপ্লেস সংযোগ', '1-Click Multi-Marketplace Syndication');
  String get multiChannelSyndicationSub => _t('সরকারি GeM, ONDC ও প্রধান ই-কমার্স প্ল্যাটফর্মে একযোগে প্রকাশ করুন', 'Publish simultaneously to Govt GeM, ONDC & major e-commerce platforms');
  String get channelGem => _t('🏛️ সরকারি GeM (GeM Portal)', '🏛️ Govt e-Marketplace (GeM)');
  String get channelOndc => _t('🌐 জাতীয় ওএনডিসি (ONDC Network)', '🌐 National ONDC Network');
  String get channelAmazonKarigar => _t('🛒 অ্যামাজন কারিগর (Amazon Karigar)', '🛒 Amazon Karigar');
  String get channelFlipkartSamarth => _t('🛍️ ফ্লিপকার্ট সমর্থ (Flipkart Samarth)', '🛍️ Flipkart Samarth');
  String get channelTrifed => _t('🌿 ট্রাইফেড / ট্রাইবস ইন্ডিয়া (TRIFED)', '🌿 TRIFED / Tribes India');
  String get channelKvic => _t('🧵 খাদি ও গ্রামীণ শিল্প (KVIC)', '🧵 Khadi & Village Industries (KVIC)');
  String get channelSyncStatusLive => _t('লাইভ সংযুক্ত ✓', 'Live & Synced ✓');
  String get channelSyncStatusPending => _t('সিঙ্ক হচ্ছে ⏳', 'Syncing ⏳');
  String get wholesalePricingTierTitle => _t('পাইকারি ও বাল্ক মূল্য নির্ধারণ (B2B Tiers)', 'Wholesale & B2B Tiered Pricing');
  String get retailTierLabel => _t('খুচরা (১-৯ পিস)', 'Retail (1-9 pcs)');
  String get wholesaleTierLabel => _t('পাইকারি বাল্ক (১০-৪৯ পিস)', 'Wholesale Bulk (10-49 pcs)');
  String get institutionalTierLabel => _t('প্রাতিষ্ঠানিক / সরকারি (৫০+ পিস)', 'Govt / Institutional (50+ pcs)');

  // --- BUSINESS TOOLS & VOICE KHATA ---
  String get navBusinessTools => _t('ব্যবসা মিত্র', 'Business Hub');
  String get businessToolsTitle => _t('কারিগর ব্যবসা মিত্র ও সহায়ক', 'Artisan Business Hub & Copilot');
  String get voiceKhataTitle => _t('🎙️ ডিজিটাল ভয়েস খাতা (হিসাব)', '🎙️ Digital Voice Khata (Ledger)');
  String get voiceKhataSub => _t('কথা বলে আয় ও কাঁচামালের খরচের হিসাব রাখুন সহজে', 'Record daily income & raw material expenses by voice');
  String get todayIncome => _t('আজকের বিক্রি ও আয়', "Today's Sales & Income");
  String get todayExpense => _t('আজকের কাঁচামাল খরচ', "Today's Material Expenses");
  String get netBalance => _t('চলতি সপ্তাহের নিট লাভ', 'This Week Net Profit');
  String get tapToRecordEntry => _t('হিসাব যোগ করতে মাইকে কথা বলুন', 'Tap mic to speak your sales or expense entry');
  String get sampleKhataVoiceHint => _t('যেমন বলুন: "আজ কাঁচামাল কিনতে ₹৪৫০ খরচ করেছি" অথবা "২টি শাড়ি বিক্রি করে ₹৩২০০ পেয়েছি"', 'e.g. Speak: "Spent ₹450 on clay & natural dyes today" or "Sold 2 sarees for ₹3,200"');
  String get khataVoiceEntryRecorded => _t('হিসাব সফলভাবে খাতায় যুক্ত হয়েছে!', 'Entry recorded in Khata successfully!');
  String get recentKhataEntries => _t('সাম্প্রতিক আয়-ব্যয়ের তালিকা', 'Recent Ledger Transactions');
  String get khataEntryIncome => _t('বিক্রি (আয়)', 'Income (Sale)');
  String get khataEntryExpense => _t('কাঁচামাল (খরচ)', 'Expense (Material)');

  // --- B2B BULK QUOTATION COPILOT ---
  String get b2bQuotationTitle => _t('💼 বিটুবি পাইকারি কোটেশন জেনারেটর', '💼 B2B Wholesale Quotation Generator');
  String get b2bQuotationSub => _t('হোটেল, কর্পোরেট ও রফতানিকারকদের জন্য ৩ মিনিটে প্রফেশনাল ইনভয়েস তৈরি করুন', 'Generate instant professional quotes & proforma invoices for bulk buyers');
  String get buyerOrgNameLabel => _t('ক্রেতা প্রতিষ্ঠান / হোটেলের নাম', 'Buyer Organization / Hotel Name');
  String get bulkQuantityLabel => _t('চাহিদার পরিমাণ (পিস)', 'Required Quantity (Pieces)');
  String get requiredDeliveryDate => _t('ডেলিভারির সময়সীমা', 'Required Dispatch Timeline');
  String get generateQuotationBtn => _t('পিডিএফ কোটেশন তৈরি করুন ➔', 'Generate PDF Quotation ➔');
  String get shareWhatsappBtn => _t('হোয়াটসঅ্যাপে পাঠান 📲', 'Share on WhatsApp 📲');
  String get downloadPdfQuoteBtn => _t('কোটেশন ডাউনলোড করুন 📥', 'Download PDF Invoice 📥');

  // --- AI DEMAND & FESTIVAL FORECASTER ---
  String get demandForecasterTitle => _t('📈 উৎসব ও হস্তশিল্প চাহিদা পূর্বাভাস', '📈 AI Festival Demand Forecaster');
  String get demandForecasterSub => _t('আসন্ন উৎসব ও ঋতু অনুযায়ী কোন পণ্যের চাহিদা বাড়বে তা আগে থেকেই জানুন', 'Forecast high-demand craft trends and price surges for upcoming seasons');
  String get diwaliSurgeTitle => _t('দীপাবলি ও নবরাত্রি বিশেষ চাহিদা (+৩০০% বৃদ্ধি)', 'Diwali & Navratri Surge (+300% Peak Demand)');
  String get diwaliSurgeAdvice => _t('মাটির প্রদীপ, টেরাকোটা ভাস্কর্য ও পিতলের মূর্তির চাহিদা দ্রুত বৃদ্ধি পাচ্ছে। এখনই স্টক তৈরি শুরু করলে ৩৫% বেশি লাভ নিশ্চিত হবে।', 'Terracotta Diyas and Brass Idols demand surging in Delhi & Mumbai. Prepare inventory now for 35% higher profits.');
  String get durgaPujaSurgeTitle => _t('শারদোৎসব ও তাঁতবস্ত্র চাহিদা (+২৫০% বৃদ্ধি)', 'Durga Puja & Festive Handloom Surge (+250%)');
  String get durgaPujaSurgeAdvice => _t('হাতে বোনা বালুচরি ও জামদানি শাড়ির পাইকারি অর্ডার বৃদ্ধি পাচ্ছে। সমবায় সমিতি থেকে সুতো সংগ্রহ করে দ্রুত বুনন শুরু করুন।', 'Bulk handloom saree demand peaking for festive season. Secure natural yarn early for smooth supply.');

  // --- GI TAG & AUTHENTICITY CERTIFICATE QR ---
  String get authenticityQrTitle => _t('🏷️ জিআই ট্যাগ ও অথেনটিসিটি কিউআর কোড', '🏷️ GI Tag & Authenticity Smart QR');
  String get authenticityQrSub => _t('নকল মেশিনের পণ্যের হাত থেকে রক্ষা করতে প্যাকেটের গায়ে লাগানোর স্মার্ট সার্টিফিকেট', 'Printable smart QR certificate for packaging to guarantee master artisan authenticity');
  String get generateSmartQrBtn => _t('স্মার্ট কিউআর সার্টিফিকেট তৈরি করুন 🖨️', 'Generate Printable QR Certificate 🖨️');
  String get scanPreviewNote => _t('ক্রেতারা এই কিউআর স্ক্যান করলে আপনার কারিগরি গল্প, ভিডিও এবং সরকারি জিআই প্রমাণপত্র দেখতে পাবেন।', 'When buyers scan this QR, they view your master artisan story, workshop video, and authentic GI certification.');

  // --- SCHEMES & FINANCIAL AID ---
  String get pmVishwakarmaCardTitle => _t('পিএম বিশ্বকর্মা যোজনা (PM Vishwakarma)', 'PM Vishwakarma Scheme');
  String get pmVishwakarmaBenefit => _t('১৫,০০০ টাকা ফ্রি টুলকিট অনুদান + ৫% সুদে ৩ লক্ষ টাকা জামানতহীন ঋণ', '₹15,000 Free Toolkit Grant + ₹3 Lakh Collateral-Free Loan at 5% Interest');
  String get checkEligibilityVoiceBtn => _t('ভয়েস দিয়ে যোগ্যতা পরীক্ষা করুন', 'Voice Eligibility Check');
  String get applyAssistedBtn => _t('সহজ আবেদন ফরম পূরণ ➔', '1-Tap Assisted Application ➔');


  // --- MASTER ARTISAN PROFILE & CREDENTIALS ---
  String get artisanCredentialsTitle => _t('সরকারি স্বীকৃতি ও কারিগর সনদপত্র', 'Govt Credentials & Registrations');
  String get pehchanIdCard => _t('পহচান কারিগর কার্ড (Pehchan ID)', 'Pehchan Artisan ID Card');
  String get pehchanVerified => _t('ভেরিফাইড কারিগর ✓', 'Verified Artisan ✓');
  String get pmVishwakarmaId => _t('পিএম বিশ্বকর্মা আইডি (PMV)', 'PM Vishwakarma Reg.');
  String get udyamNumber => _t('উদ্যম এমএসএমই নম্বর (Udyam)', 'Udyam MSME Reg.');
  String get bankUpiTitle => _t('ব্যাংক ও সরাসরি বিটুবি পেমেন্ট', 'Bank & Direct B2B Payouts');
  String get bankAccountDetail => _t('স্টেট ব্যাংক অফ ইন্ডিয়া ••••••৪৮২১', 'State Bank of India ••••••4821');
  String get upiIdDetail => _t('ইউপিআই: artisan.rameshwari@sbi', 'UPI: artisan.rameshwari@sbi');
  String get activeSyndicationsTitle => _t('সংযুক্ত সরকারি ও বিটুবি চ্যানেল', 'Connected Govt & B2B Channels');
  String get menuCommunityCircle => _t('কারিগর সংঘ ও সমাজ', 'Artisan Community Circle');
  String get menuGiCertificatePrint => _t('জিআই স্মার্ট কিউআর সনদপত্র', 'GI Smart QR Certificate');


  // --- DIRECT B2B MARKET EXPORT & PITCH ---
  String get sendToB2bMarketplacesTitle => _t('পাইকারি ও বিটুবি বাজারে পাঠান (B2B Export)', 'Send to Major B2B & Govt Markets');
  String get sendToB2bMarketplacesSub => _t('সরকারি GeM পোর্টাল, ONDC ও কর্পোরেট ক্রেতাদের কাছে সরাসরি পণ্যের ক্যাটালগ পাঠান', 'Send catalog directly to Govt GeM, ONDC & corporate bulk buyers');
  String get directB2bPitchBtn => _t('হোটেল ও কর্পোরেট ক্রেতাদের ক্যাটালগ পাঠান ➔', 'Direct B2B Pitch to Hotels & Corporates ➔');
  String get broadcastToAllB2bBtn => _t('১-ক্লিকে সকল বিটুবি বাজারে প্রকাশ করুন 🚀', 'Broadcast to All B2B Marketplaces 🚀');
  String get b2bPitchSuccessMsg => _t('তাজ হোটেল, সরকারি GeM ও ONDC বিটুবি নেটওয়ার্কে ক্যাটালগ পাঠানো হয়েছে!', 'Product pitch sent to Taj Hotels, GeM & ONDC B2B networks!');

}
