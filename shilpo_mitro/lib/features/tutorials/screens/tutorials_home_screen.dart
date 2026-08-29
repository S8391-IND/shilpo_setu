import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/services/voice_assistant_service.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../widgets/ai_video_lesson_player.dart';

const Color _saffronGold = Color(0xFFFF9933);
const Color _goldenYellow = Color(0xFFFFD54F);
const Color _forestGreen = Color(0xFF2E7D32);

class TutorialsHomeScreen extends ConsumerStatefulWidget {
  const TutorialsHomeScreen({super.key});

  @override
  ConsumerState<TutorialsHomeScreen> createState() => _TutorialsHomeScreenState();
}

class _TutorialsHomeScreenState extends ConsumerState<TutorialsHomeScreen> {
  final Set<String> _completedLessons = {'photo_1', 'voice_1'};
  String? _currentlyPlayingLessonId;

  // Multilingual Tutorial Content Database covering All Major Indian Languages
  static const Map<String, Map<String, dynamic>> _tutorialContent = {
    'bn': {
      'academyTitle': '🎓 কারিগর ডিজিটাল পাঠশালা',
      'academySubtitle': 'নিজের ভাষায় শিখুন কীভাবে ঘরে বসে অনলাইনে হস্তশিল্প বিক্রি করবেন',
      'progressLabel': 'আপনার প্রশিক্ষণ অগ্রগতি',
      'completedBadge': 'ডিজিটাল কারিগর সার্টিফিকেট আনলক হবে',
      'listenAll': '🔊 পুরো পাঠ শুনুন',
      'tryLive': 'হাতেনাতে চেষ্টা করুন',
      'markDone': 'সম্পন্ন চিহ্নিত করুন',
      'modules': [
        {
          'id': 'mod_photo',
          'title': '📸 ১. মোবাইল ফটোগ্রাফি ম্যাজিক',
          'subtitle': 'সাধারণ আলোতে স্টুডিও মানের ছবি তোলার গোপন কৌশল',
          'color': Color(0xFFEA580C),
          'icon': Icons.camera_alt_rounded,
          'lessons': [
            {
              'id': 'photo_1',
              'title': 'দিনের আলো ও ৪৫ ডিগ্রি কোণে ছবি তোলা',
              'duration': '২ মিনিট',
              'audioText': 'আপনার শাড়ি, পোড়ামাটির পাত্র বা কাঠের কাজ জানালার কাছে সকালের নরম আলোতে রাখুন। ক্যামেরা সরাসরি ৪৫ ডিগ্রি কোণে ধরে স্পষ্ট ছবি তুলুন।',
              'steps': [
                'কখনই তীব্র রোদে বা ফ্ল্যাশ লাইট দিয়ে ছবি তুলবেন না',
                'জানালার কাছে প্রাকৃতিক আলোতে পণ্যটি রাখুন',
                'ক্যামেরা স্থির রেখে স্ক্রিনে ট্যাপ করে ফোকাস করুন',
                'শাড়ির জন্য সোজা ওপর থেকে ফ্ল্যাট-লে ছবি সবচেয়ে ভালো'
              ],
              'actionRoute': '/seller/dashboard/studio',
              'actionLabel': '📷 ক্যামেরা অন করে চেষ্টা করুন',
            },
            {
              'id': 'photo_2',
              'title': 'এআই দিয়ে ব্যাকগ্রাউন্ড পরিষ্কার ও শ্যাডো যুক্ত করা',
              'duration': '৩ মিনিট',
              'audioText': 'এআই স্টুডিও আপনার অগোছালো ঘর বা কারখানার পটভূমি সরিয়ে দুধ-সাদা অথবা রয়াল সিল্কের স্টুডিও ব্যাকগ্রাউন্ড তৈরি করে দেয়।',
              'steps': [
                'ছবি তোলার পর এআই স্বয়ংক্রিয়ভাবে ব্যাকগ্রাউন্ড মুছে ফেলে',
                'হোয়াইট, ক্রাফট পেপার বা রয়াল সিল্ক ব্যাকড্রপ বেছে নিন',
                'ন্যাচারাল ড্রপ-শ্যাডো স্বয়ংক্রিয়ভাবে তৈরি হবে',
                'বিফোর-আফটার স্লাইডার টেনে ফলাফল দেখুন'
              ],
              'actionRoute': '/seller/dashboard/studio/enhance',
              'actionLabel': '✨ এআই স্টুডিওতে যান',
            },
          ]
        },
        {
          'id': 'mod_voice',
          'title': '🎙️ ২. মুখে বলে দোকান সাজানো (ভয়েস লিস্টিং)',
          'subtitle': 'টাইপ না করে শুধু বাংলায় কথা বলে পণ্যের নাম ও বিবরণ তৈরি',
          'color': Color(0xFF2563EB),
          'icon': Icons.mic_rounded,
          'lessons': [
            {
              'id': 'voice_1',
              'title': 'মাইকে কথা বলার সঠিক নিয়ম',
              'duration': '২ মিনিট',
              'audioText': 'মাইক বাটনে চাপ দিয়ে পণ্যের উপাদান, কত দিন সময় লেগেছে এবং এর বিশেষত্ব নিজের ভাষায় বলুন। এআই স্বয়ংক্রিয়ভাবে ইংরেজি ও হিন্দিতে রূপান্তর করবে।',
              'steps': [
                'শান্ত পরিবেশে মাইক বোতামে চাপুন',
                'পণ্যের নাম, উপাদান ও বিশেষত্ব সংক্ষেপে বলুন',
                'তৈরি করতে কত সময় লেগেছে তা উল্লেখ করুন',
                'এআই চমৎকার আকর্ষণীয় বিবরণ তৈরি করবে'
              ],
              'actionRoute': '/seller/dashboard/studio/voice',
              'actionLabel': '🎙️ ভয়েস রেকর্ড করে দেখুন',
            },
          ]
        },
        {
          'id': 'mod_price',
          'title': '💰 ৩. সঠিক ও লাভজনক দাম নির্ধারণ',
          'subtitle': 'কাঁচামাল ও শ্রমঘণ্টা হিসাব করে সঠিক বাজার দর নির্বাচন',
          'color': Color(0xFF059669),
          'icon': Icons.monetization_on_rounded,
          'lessons': [
            {
              'id': 'price_1',
              'title': 'ন্যায্য মূল্য ফর্মুলা (কাঁচামাল + শ্রম + মুনাফা)',
              'duration': '৩ মিনিট',
              'audioText': 'সুতো বা মাটির দামের সাথে আপনার কাজের ঘণ্টা এবং ২০ শতাংশ লাভ যুক্ত করে সঠিক দাম নির্ধারণ করুন। মধ্যস্বত্বভোগী ছাড়া পুরো লাভ আপনার।',
              'steps': [
                'মোট কাঁচামালের খরচ হিসাব করুন',
                'আপনার দৈনিক শ্রমের ন্যায্য পারিশ্রমিক যোগ করুন',
                'প্যাকিং ও ডেলিভারি খরচের জন্য সামান্য অংশ রাখুন',
                'কমপক্ষে ২০ থেকে ৩০ শতাংশ নিট লাভ রাখুন'
              ],
              'actionRoute': '/seller/dashboard/studio/pricing',
              'actionLabel': '📊 প্রাইসিং গেজ মিটার দেখুন',
            },
          ]
        },
        {
          'id': 'mod_orders',
          'title': '📦 ৪. নিরাপদ প্যাকিং ও দ্রুত ডেলিভারি',
          'subtitle': 'ভাঙন রোধে মজবুত প্যাকেজিং ও কুরিয়ার হ্যান্ডওভার',
          'color': Color(0xFF7C3AED),
          'icon': Icons.local_shipping_rounded,
          'lessons': [
            {
              'id': 'pack_1',
              'title': 'পোড়ামাটি, গহনা ও শাড়ির প্যাকেজিং নিয়ম',
              'duration': '৩ মিনিট',
              'audioText': 'টেরাকোটা ও কাঠের কাজের ক্ষেত্রে বাবল র‍্যাপ দিয়ে দুটি শক্ত বাক্সের ভেতর রাখুন। শাড়ির ক্ষেত্রে ওয়াটারপ্রুফ ব্যাগে সিল করুন।',
              'steps': [
                'পোড়ামাটির ক্ষেত্রে বাবল র‍্যাপে ৩ স্তর মুড়ে দিন',
                'বাক্সে যেন ফাঁকা জায়গা না থাকে তা নিশ্চিত করুন',
                'অ্যাপ থেকে প্রিন্ট করা শিপিং লেবেল বাক্সের ওপরে লাগান',
                'ডেলিভারি বয় এলে ওটিপি বা সই দিয়ে হ্যান্ডওভার করুন'
              ],
              'actionRoute': '/seller/orders',
              'actionLabel': '📦 অর্ডার তালিকা দেখুন',
            },
          ]
        },
        {
          'id': 'mod_chat',
          'title': '💬 ৫. ক্রেতার সাথে চ্যাট ও কাস্টম অর্ডার',
          'subtitle': 'সরাসরি ক্রেতার পছন্দ অনুযায়ী নকশা তৈরি ও দরদাম',
          'color': Color(0xFF0284C7),
          'icon': Icons.forum_rounded,
          'lessons': [
            {
              'id': 'chat_1',
              'title': 'কাস্টম অর্ডার অফার গ্রহণ ও প্রস্তাব পাঠানো',
              'duration': '২ মিনিট',
              'audioText': 'ক্রেতারা নিজের পছন্দের ডিজাইন চাইলে আপনি চ্যাটের মাধ্যমে দাম ও সময় প্রস্তাব পাঠাতে পারেন। ক্রেতা রাজি হলে অগ্রিম বুকিং নিশ্চিত হয়।',
              'steps': [
                'ক্রেতার মেসেজ এলে ভয়েস বা টেক্সটে উত্তর দিন',
                'কাস্টম ডিজাইনের ছবি বা নমুনা শেয়ার করুন',
                'অ্যাপের ভেতর থেকে সরাসরি প্রাইস অফার কার্ড পাঠান',
                'অর্ডার গ্রহণ করার পর তৈরি শুরু করুন'
              ],
              'actionRoute': '/chat',
              'actionLabel': '💬 চ্যাট সেন্টারে যান',
            },
          ]
        },
        {
          'id': 'mod_govt',
          'title': '🏛️ ৬. সরকারি লোন, মেলা ও কারিগর সুবিধা',
          'subtitle': 'পিএম বিশ্বকর্মা, মুদ্রা লোন ও সরকারি মেলায় বিনামূল্যে স্টল',
          'color': Color(0xFFB45309),
          'icon': Icons.account_balance_rounded,
          'lessons': [
            {
              'id': 'govt_1',
              'title': 'পিএম বিশ্বকর্মা যোজনা ও ৫% সুদে লোন',
              'duration': '৩ মিনিট',
              'audioText': 'কারিগর হিসেবে আপনি জামানত ছাড়া ৩ লাখ টাকা পর্যন্ত স্বল্প সুদের লোন এবং ১৫ হাজার টাকার আধুনিক টুলকিট অনুদান পেতে পারেন।',
              'steps': [
                'আপনার কারিগর কার্ড বা আধার নম্বর অ্যাপে যুক্ত করুন',
                'লোন ও আর্থিক সহায়তার ফর্ম এক ক্লিকে ডাউনলোড করুন',
                'জাতীয় ও আন্তর্জাতিক হস্তশিল্প মেলার নোটিফিকেশন দেখুন'
              ],
              'actionRoute': '/seller/dashboard/financial-aid',
              'actionLabel': '🏛️ সরকারি স্কিম দেখুন',
            },
          ]
        },
      ]
    },
    'hi': {
      'academyTitle': '🎓 शिल्पकार डिजिटल पाठशाला',
      'academySubtitle': 'अपनी भाषा में सीखें घर बैठे ऑनलाइन हस्तशिल्प बेचने के आसान तरीके',
      'progressLabel': 'आपकी प्रशिक्षण प्रगति',
      'completedBadge': 'डिजिटल शिल्पकार प्रमाण पत्र अनलॉक होगा',
      'listenAll': '🔊 पूरा पाठ सुनें',
      'tryLive': 'हाथों-हाथ अभ्यास करें',
      'markDone': 'पूर्ण चिह्नित करें',
      'modules': [
        {
          'id': 'mod_photo',
          'title': '📸 १. मोबाइल फोटोग्राफी मैजिक',
          'subtitle': 'साधारण कमरे में स्टूडियो जैसी खूबसूरत फोटो खींचने के तरीके',
          'color': Color(0xFFEA580C),
          'icon': Icons.camera_alt_rounded,
          'lessons': [
            {
              'id': 'photo_1',
              'title': 'प्राकृतिक रोशनी और ४५ डिग्री कोण में फोटो लेना',
              'duration': '२ मिनट',
              'audioText': 'अपनी साड़ी या मिट्टी के बर्तन को खिड़की के पास सुबह की धूप में रखें और ४५ डिग्री के कोण से साफ फोटो खींचें।',
              'steps': [
                'सीधी तेज धूप या फ्लैश लाइट का उपयोग न करें',
                'खिड़की के पास प्राकृतिक रोशनी में उत्पाद रखें',
                'कैमरा स्थिर रखें और फोकस करने के लिए स्क्रीन छुएं',
                'वस्त्रों के लिए ऊपर से समतल फोटो लें'
              ],
              'actionRoute': '/seller/dashboard/studio',
              'actionLabel': '📷 कैमरा खोलकर अभ्यास करें',
            },
            {
              'id': 'photo_2',
              'title': 'एआई से बैकग्राउंड हटाना और स्टूडियो शैडो जोड़ना',
              'duration': '३ मिनट',
              'audioText': 'एआई स्टूडियो आपकी कमरे की भीड़भाड़ हटाकर सफेद या रॉयल सिल्क बैकग्राउंड लगा देता है।',
              'steps': [
                'फोटो खींचते ही बैकग्राउंड अपने आप हट जाता है',
                'व्हाइट, क्राफ्ट पेपर या सिल्क बैकड्रॉप चुनें',
                'नेचुरल ड्रॉप शैडो अपने आप बन जाएगा'
              ],
              'actionRoute': '/seller/dashboard/studio/enhance',
              'actionLabel': '✨ एआई स्टूडियो देखें',
            },
          ]
        },
        {
          'id': 'mod_voice',
          'title': '🎙️ २. बोलकर दुकान सजाएं (वॉइस लिस्टिंग)',
          'subtitle': 'टाइपिंग की जरूरत नहीं, अपनी बोली में बोलकर बनाएं उत्पाद विवरण',
          'color': Color(0xFF2563EB),
          'icon': Icons.mic_rounded,
          'lessons': [
            {
              'id': 'voice_1',
              'title': 'माइक में बोलने का सही तरीका',
              'duration': '२ मिनट',
              'audioText': 'माइक बटन दबाकर अपने उत्पाद की सामग्री, बनाने का समय और खासियत अपनी भाषा में बोलें।',
              'steps': [
                'शांत जगह पर माइक का बटन दबाएं',
                'उत्पाद का नाम, सामग्री और खासियत बताएं',
                'कितने दिन में तैयार हुआ यह बताएं',
                'एआई अपने आप हिंदी और अंग्रेजी में सुंदर विवरण बनाएगा'
              ],
              'actionRoute': '/seller/dashboard/studio/voice',
              'actionLabel': '🎙️ आवाज रिकॉर्ड करके देखें',
            },
          ]
        },
        {
          'id': 'mod_price',
          'title': '💰 ३. सही और लाभकारी मूल्य निर्धारण',
          'subtitle': 'कच्चा माल और मेहनत जोड़कर सही बाजार दर तय करें',
          'color': Color(0xFF059669),
          'icon': Icons.monetization_on_rounded,
          'lessons': [
            {
              'id': 'price_1',
              'title': 'उचित मूल्य फॉर्मूला (लागत + मजदूरी + मुनाफा)',
              'duration': '३ मिनट',
              'audioText': 'कच्चे माल की लागत में अपनी दैनिक मजदूरी और बीस प्रतिशत मुनाफा जोड़कर सही दाम तय करें।',
              'steps': [
                'कच्चे माल की कुल लागत जोड़ें',
                'अपनी मेहनत का उचित मेहनताना जोड़ें',
                'कम से कम बीस से पच्चीस प्रतिशत शुद्ध मुनाफा रखें'
              ],
              'actionRoute': '/seller/dashboard/studio/pricing',
              'actionLabel': '📊 प्राइस गेज मीटर देखें',
            },
          ]
        },
        {
          'id': 'mod_govt',
          'title': '🏛️ ४. सरकारी लोन और शिल्पकार योजनाएं',
          'subtitle': 'पीएम विश्वकर्मा योजना के तहत ५% ब्याज पर ऋण',
          'color': Color(0xFFB45309),
          'icon': Icons.account_balance_rounded,
          'lessons': [
            {
              'id': 'govt_1',
              'title': 'पीएम विश्वकर्मा योजना में ३ लाख तक का लोन',
              'duration': '३ मिनट',
              'audioText': 'शिल्पकार के रूप में आप बिना गारंटी ३ लाख रुपये तक का सस्ता ऋण और १५ हजार का टूलकिट अनुदान पा सकते हैं।',
              'steps': [
                'अपना कारीगर कार्ड या आधार ऐप में जोड़ें',
                'वित्तीय सहायता का फॉर्म एक क्लिक में भरें'
              ],
              'actionRoute': '/seller/dashboard/financial-aid',
              'actionLabel': '🏛️ सरकारी योजनाएं देखें',
            },
          ]
        },
      ]
    },
    'ta': {
      'academyTitle': '🎓 கைவினைஞர் டிஜிட்டல் பாடம்',
      'academySubtitle': 'உங்கள் தாய்மொழியில் கைவினைப் பொருட்களை ஆன்லைனில் விற்க கற்றுக்கொள்ளுங்கள்',
      'progressLabel': 'பயிற்சி நிலை',
      'completedBadge': 'சான்றளிக்கப்பட்ட கைவினைஞர் பேட்ஜ் கிடைக்கும்',
      'listenAll': '🔊 பாடத்தை கேளுங்கள்',
      'tryLive': 'நேரடியாக முயற்சிக்கவும்',
      'markDone': 'முடிந்தது என குறிக்கவும்',
      'modules': [
        {
          'id': 'mod_photo',
          'title': '📸 1. மொபைல் போட்டோகிராபி மேஜிக்',
          'subtitle': 'வீட்டு வெளிச்சத்தில் ஸ்டுடியோ தர புகைப்படங்கள் எடுக்கும் முறை',
          'color': Color(0xFFEA580C),
          'icon': Icons.camera_alt_rounded,
          'lessons': [
            {
              'id': 'photo_1',
              'title': 'இயற்கை ஒளி மற்றும் 45° கோணத்தில் படம் எடுத்தல்',
              'duration': '2 நிமிடம்',
              'audioText': 'உங்கள் சேலை அல்லது சுடுமண் பானையை ஜன்னல் அருகே வைத்து 45 டிகிரி கோணத்தில் படம் எடுக்கவும்.',
              'steps': [
                'நேரடி வெயிலை தவிர்க்கவும்',
                'ஜன்னல் அருகே மென்மையான வெளிச்சத்தில் வைக்கவும்',
                'தொடுதிரையில் ஃபோகஸ் செய்து படம் எடுக்கவும்'
              ],
              'actionRoute': '/seller/dashboard/studio',
              'actionLabel': '📷 கேமராவை திறக்கவும்',
            },
          ]
        },
        {
          'id': 'mod_voice',
          'title': '🎙️ 2. குரல் மூலம் பட்டியலிடுதல்',
          'subtitle': 'டைப் செய்யாமல் பேசி பொருள் விவரங்களை உருவாக்குங்கள்',
          'color': Color(0xFF2563EB),
          'icon': Icons.mic_rounded,
          'lessons': [
            {
              'id': 'voice_1',
              'title': 'மைக்கில் பேசும் முறை',
              'duration': '2 நிமிடம்',
              'audioText': 'மைக் பட்டனை அழுத்தி கைவினைப் பொருளின் பெயர், மூலப்பொருள் மற்றும் செய்யும் கால அளவை தமிழில் பேசுங்கள்.',
              'steps': [
                'அமைதியான இடத்தில் மைக் பட்டனை அழுத்தவும்',
                'பொருளின் சிறப்பு அம்சங்களை விவரிக்கவும்',
                'AI தானாகவே ஆங்கிலத்தில் மொழிபெயர்க்கும்'
              ],
              'actionRoute': '/seller/dashboard/studio/voice',
              'actionLabel': '🎙️ குரல் பதிவு செய்க',
            },
          ]
        },
      ]
    },
    'te': {
      'academyTitle': '🎓 కళాకారుల డిజిటల్ పాఠశాల',
      'academySubtitle': 'మీ సొంత భాషలో ఆన్‌లైన్ హస్తకళల అమ్మకాలను నేర్చుకోండి',
      'progressLabel': 'శిక్షణ పురోగతి',
      'completedBadge': 'సర్టిఫైడ్ డిజిటల్ ఆర్టిసాన్ బ్యాడ్జ్ అన్‌లాక్ అవుతుంది',
      'listenAll': '🔊 పాఠాన్ని వినండి',
      'tryLive': 'ఇప్పుడే ప్రయత్నించండి',
      'markDone': 'పూర్తయినట్లు గుర్తించండి',
      'modules': [
        {
          'id': 'mod_photo',
          'title': '📸 1. మొబైల్ ఫోటోగ్రఫీ మ్యాజిక్',
          'subtitle': 'స్టూడియో నాణ్యతతో ఫోటోలు తీసే పద్ధతులు',
          'color': Color(0xFFEA580C),
          'icon': Icons.camera_alt_rounded,
          'lessons': [
            {
              'id': 'photo_1',
              'title': 'సహజ వెలుతురు మరియు 45° కోణంలో ఫోటో తీయడం',
              'duration': '2 నిమిషాలు',
              'audioText': 'మీ చేనేత చీర లేదా మట్టి పాత్రను కిటికీ దగ్గర ఉంచి 45 డిగ్రీల కోణంలో స్పష్టమైన ఫోటో తీయండి.',
              'steps': [
                'తీవ్రమైన ఎండలో ఫోటో తీయవద్దు',
                'సహజమైన వెలుతురులో వస్తువును ఉంచండి',
                'స్క్రీన్ పై ట్యాప్ చేసి ఫోకస్ లాక్ చేయండి'
              ],
              'actionRoute': '/seller/dashboard/studio',
              'actionLabel': '📷 కెమెరా తెరవండి',
            },
          ]
        },
        {
          'id': 'mod_voice',
          'title': '🎙️ 2. మాట్లాడి వివరాలు నమోదు చేయడం',
          'subtitle': 'టైప్ చేయకుండా మీ గొంతుతో వస్తువుల వివరాలు నమోదు చేయండి',
          'color': Color(0xFF2563EB),
          'icon': Icons.mic_rounded,
          'lessons': [
            {
              'id': 'voice_1',
              'title': 'మైక్‌లో మాట్లాడే విధానం',
              'duration': '2 నిమిషాలు',
              'audioText': 'మైక్ బటన్ నొక్కి వస్తువు తయారీ సమయం, ముడి పదార్థాల వివరాలు మీ భాషలో చెప్పండి.',
              'steps': [
                'ప్రశాంతమైన వాతావరణంలో మైక్ నొక్కండి',
                'వస్తువు ప్రత్యేకతలను వివరించండి'
              ],
              'actionRoute': '/seller/dashboard/studio/voice',
              'actionLabel': '🎙️ వాయిస్ రికార్డ్ చేయండి',
            },
          ]
        },
      ]
    },
    'mr': {
      'academyTitle': '🎓 कारागीर डिजिटल पाठशाळा',
      'academySubtitle': 'आपल्या भाषेत शिका हस्तकला ऑनलाईन विकण्याची सोपी पद्धत',
      'progressLabel': 'प्रशिक्षण प्रगती',
      'completedBadge': 'प्रमाणित डिजिटल कारागीर बॅज मिळेल',
      'listenAll': '🔊 संपूर्ण पाठ ऐका',
      'tryLive': 'प्रत्यक्ष करून पहा',
      'markDone': 'पूर्ण म्हणून चिन्हांकित करा',
      'modules': [
        {
          'id': 'mod_photo',
          'title': '📸 १. मोबाईल फोटोग्राफी जादू',
          'subtitle': 'घरातल्या प्रकाशात स्टुडिओसारखे फोटो काढण्याचे तंत्र',
          'color': Color(0xFFEA580C),
          'icon': Icons.camera_alt_rounded,
          'lessons': [
            {
              'id': 'photo_1',
              'title': 'सूर्यप्रकाश आणि ४५ अंश कोनात फोटो काढणे',
              'duration': '२ मिनिटे',
              'audioText': 'आपली पैठणी साडी किंवा मातीची वस्तू खिडकीजवळ सकाळच्या प्रकाशात ठेवा आणि ४५ अंश कोनात फोटो काढा.',
              'steps': [
                'खिडकीजवळ नैसर्गिक प्रकाशात वस्तू ठेवा',
                'स्क्रीनवर टॅप करून फोकस लॉक करा'
              ],
              'actionRoute': '/seller/dashboard/studio',
              'actionLabel': '📷 कॅमेरा उघडा',
            },
          ]
        },
      ]
    },
    'gu': {
      'academyTitle': '🎓 કારીગર ડિજિટલ પાઠશાળા',
      'academySubtitle': 'તમારી ભાષામાં શીખો હસ્તકળા ઓનલાઇન વેચવાની સરળ રીત',
      'progressLabel': 'તાલીમ પ્રગતિ',
      'completedBadge': 'પ્રમાણિત ડિજિટલ કારીગર બેજ મળશે',
      'listenAll': '🔊 પાઠ સાંભળો',
      'tryLive': 'લાઈવ પ્રયાસ કરો',
      'markDone': 'પૂર્ણ ચિહ્નિત કરો',
      'modules': [
        {
          'id': 'mod_photo',
          'title': '📸 ૧. મોબાઇલ ફોટોગ્રાફી મેજિક',
          'subtitle': 'કુદરતી પ્રકાશમાં સ્ટુડિયો જેવા ફોટો પાડવાની રીત',
          'color': Color(0xFFEA580C),
          'icon': Icons.camera_alt_rounded,
          'lessons': [
            {
              'id': 'photo_1',
              'title': 'કુદરતી પ્રકાશ અને ૪૫ અંશ ખૂણે ફોટો લેવો',
              'duration': '૨ મિનિટ',
              'audioText': 'તમારી પટોળા સાડી કે માટીની કલાકૃતિને બારી પાસે રાખી ૪૫ અંશ ખૂણે સ્પષ્ટ ફોટો લો.',
              'steps': [
                'બારી પાસે કુદરતી પ્રકાશમાં વસ્તુ રાખો',
                'સ્ક્રીન પર ટેપ કરી ફોકસ લોક કરો'
              ],
              'actionRoute': '/seller/dashboard/studio',
              'actionLabel': '📷 કેમેરા ચાલુ કરો',
            },
          ]
        },
      ]
    },
    'en': {
      'academyTitle': '🎓 Crafter Digital Academy',
      'academySubtitle': 'Master online craft selling & AI studio tools in your native language',
      'progressLabel': 'Your Training Progress',
      'completedBadge': 'Certified Digital Artisan Badge Unlock',
      'listenAll': '🔊 Listen to Lesson',
      'tryLive': 'Try It Now Live',
      'markDone': 'Mark as Done',
      'modules': [
        {
          'id': 'mod_photo',
          'title': '📸 1. Mobile Craft Photography',
          'subtitle': 'Capture studio-grade craft photos using simple smartphone daylight',
          'color': Color(0xFFEA580C),
          'icon': Icons.camera_alt_rounded,
          'lessons': [
            {
              'id': 'photo_1',
              'title': 'Natural Daylight & 45-Degree Framing',
              'duration': '2 min',
              'audioText': 'Place your craft near a window in soft morning light. Hold camera steady at 45 degrees for 3D depth.',
              'steps': [
                'Avoid harsh flash or direct glare',
                'Position craft in soft indirect daylight',
                'Tap screen to lock crisp focus on textures',
                'Flat-lay from above works best for sarees and shawls'
              ],
              'actionRoute': '/seller/dashboard/studio',
              'actionLabel': '📷 Open Camera Studio',
            },
            {
              'id': 'photo_2',
              'title': 'AI Studio Background Removal & Grounding Shadows',
              'duration': '3 min',
              'audioText': 'Our AI engine automatically removes workshop clutter and places your craft on white, kraft paper, or royal silk backdrops.',
              'steps': [
                'Automatic U2Net background segmentation',
                'Choose Pure White, Kraft Paper, or Silk Backdrops',
                'Realistic grounding contact shadow prevents floating look',
                'Export high-resolution comparison graphic'
              ],
              'actionRoute': '/seller/dashboard/studio/enhance',
              'actionLabel': '✨ Try AI Studio',
            },
          ]
        },
        {
          'id': 'mod_voice',
          'title': '🎙️ 2. Voice-First Cataloguing',
          'subtitle': 'Zero typing needed. Just speak in your native dialect',
          'color': Color(0xFF2563EB),
          'icon': Icons.mic_rounded,
          'lessons': [
            {
              'id': 'voice_1',
              'title': 'How to Describe Your Craft via Voice',
              'duration': '2 min',
              'audioText': 'Press the mic and describe raw materials, days taken to craft, and cultural significance in your mother tongue.',
              'steps': [
                'Press mic in a quiet space',
                'Mention raw materials (silk, terracotta, teak)',
                'State crafting technique and GI heritage origin',
                'AI generates SEO titles and multilingual descriptions'
              ],
              'actionRoute': '/seller/dashboard/studio/voice',
              'actionLabel': '🎙️ Try Voice Recording',
            },
          ]
        },
        {
          'id': 'mod_price',
          'title': '💰 3. Fair Market Pricing',
          'subtitle': 'Calculate raw material costs + labor hours + profit margin',
          'color': Color(0xFF059669),
          'icon': Icons.monetization_on_rounded,
          'lessons': [
            {
              'id': 'price_1',
              'title': 'Fair Price Formula (Material + Labor + Profit)',
              'duration': '3 min',
              'audioText': 'Add raw material costs to your daily artisan labor wage, packaging, and a minimum 20% profit margin.',
              'steps': [
                'Calculate total raw material investment',
                'Add fair hourly craftsmanship wage',
                'Set price gauge inside the green fair market zone'
              ],
              'actionRoute': '/seller/dashboard/studio/pricing',
              'actionLabel': '📊 View Price Gauge',
            },
          ]
        },
      ]
    },
  };

  Map<String, dynamic> _getContent(String lang) {
    if (_tutorialContent.containsKey(lang)) {
      return _tutorialContent[lang]!;
    }
    return _tutorialContent['bn']!; // Default to Bengali
  }

  void _playAudioLesson(String lessonId, String audioText, String lang) {
    final voiceService = ref.read(voiceAssistantProvider.notifier);
    if (_currentlyPlayingLessonId == lessonId) {
      voiceService.stop();
      setState(() => _currentlyPlayingLessonId = null);
    } else {
      setState(() => _currentlyPlayingLessonId = lessonId);
      voiceService.speak(message: audioText);
    }
  }

  void _showLessonDetailModal(Map<String, dynamic> lesson, String lang, Map<String, dynamic> content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  // Modal Handle
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12),
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.school_rounded, color: Color(0xFFEA580C), size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lesson['title'],
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5, color: Color(0xFF0F172A)),
                              ),
                              Text(
                                '⏱️ ${lesson['duration']} · AI ভিডিও ও অডিও নির্দেশিকা',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.grey),
                          onPressed: () {
                            ref.read(voiceAssistantProvider.notifier).stop();
                            Navigator.pop(ctx);
                          },
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Lesson Body with AI Video Player & Audio
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(18.0),
                      children: [
                        // AI Generated Video Lesson Player with Live Visual Simulation in User's Language
                        AiVideoLessonPlayer(
                          lessonId: lesson['id'],
                          title: lesson['title'],
                          audioText: lesson['audioText'],
                          lessonType: lesson['id'].toString(),
                          onCompleted: () {
                            setState(() {
                              _completedLessons.add(lesson['id']);
                            });
                            setModalState(() {});
                          },
                        ),
                        const SizedBox(height: 18),

                        // Audio & Text Narrator Overview
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFF7ED), Color(0xFFFEF3C7)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Row(
                            children: [
                              IconButton.filled(
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFFEA580C),
                                ),
                                icon: Icon(
                                  _currentlyPlayingLessonId == lesson['id'] ? Icons.stop_rounded : Icons.volume_up_rounded,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  _playAudioLesson(lesson['id'], lesson['audioText'], lang);
                                  setModalState(() {});
                                },
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _currentlyPlayingLessonId == lesson['id'] ? '🔊 অডিও চলছে... শুনুন' : content['listenAll'],
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF78350F)),
                                    ),
                                    Text(
                                      lesson['audioText'],
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 11.5, color: Colors.brown.shade800),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        const Text(
                          '📌 গুরুত্বপূর্ণ নির্দেশিকা ও ধাপসমূহ:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 10),

                        // Steps list
                        ...List.generate(
                          (lesson['steps'] as List).length,
                          (i) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 2),
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEFF6FF),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(color: Color(0xFF2563EB), fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    lesson['steps'][i],
                                    style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom Action Buttons
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -3)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFEA580C),
                              side: const BorderSide(color: Color(0xFFEA580C)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: Icon(
                              _completedLessons.contains(lesson['id']) ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                            ),
                            label: Text(
                              _completedLessons.contains(lesson['id']) ? 'সম্পন্ন ✅' : content['markDone'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              setState(() {
                                if (_completedLessons.contains(lesson['id'])) {
                                  _completedLessons.remove(lesson['id']);
                                } else {
                                  _completedLessons.add(lesson['id']);
                                }
                              });
                              setModalState(() {});
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEA580C),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: Text(
                              lesson['actionLabel'] ?? content['tryLive'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              ref.read(voiceAssistantProvider.notifier).stop();
                              Navigator.pop(ctx);
                              if (lesson['actionRoute'] != null) {
                                context.push(lesson['actionRoute']);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final content = _getContent(selectedLanguage);
    final modules = content['modules'] as List;

    // Count total lessons
    int totalLessons = 0;
    for (var m in modules) {
      totalLessons += ((m['lessons'] ?? []) as List).length;
    }
    if (totalLessons == 0) totalLessons = 6;
    final progressPercent = (_completedLessons.length / totalLessons).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () {
            ref.read(voiceAssistantProvider.notifier).stop();
            context.pop();
          },
        ),
        title: Text(
          content['academyTitle'],
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up_rounded, color: Color(0xFFEA580C)),
            tooltip: 'সহায়িকা শুনুন',
            onPressed: () {
              final voiceService = ref.read(voiceAssistantProvider.notifier);
              voiceService.speak(
                message: selectedLanguage == 'hi'
                    ? 'शिल्पकार डिजिटल पाठशाला में आपका स्वागत है। यहां आप फोटो खींचना और बोलकर दुकान सजाना सीख सकते हैं।'
                    : (selectedLanguage == 'en'
                        ? 'Welcome to Crafter Digital Academy. Learn craft photography and voice cataloguing in your own language.'
                        : 'কারিগর ডিজিটাল পাঠশালায় আপনাকে স্বাগতম। এখানে আপনি ছবি তোলা, মুখে বলে বিবরণ লেখা এবং সরকারি ঋণ পাওয়ার সব নিয়ম শিখতে পারবেন।'),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        children: [
          // 1. Language Quick Switcher Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.translate_rounded, color: Color(0xFFEA580C), size: 20),
                const SizedBox(width: 8),
                const Text(
                  'ভাষা / Language:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF334155)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildLangChip('বাংলা', 'bn', selectedLanguage),
                        _buildLangChip('हिन्दी', 'hi', selectedLanguage),
                        _buildLangChip('English', 'en', selectedLanguage),
                        _buildLangChip('தமிழ்', 'ta', selectedLanguage),
                        _buildLangChip('తెలుగు', 'te', selectedLanguage),
                        _buildLangChip('मराठी', 'mr', selectedLanguage),
                        _buildLangChip('ગુજરાતી', 'gu', selectedLanguage),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Training Progress Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      content['progressLabel'],
                      style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: _saffronGold.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _saffronGold.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        '${_completedLessons.length} / $totalLessons পাঠ সম্পন্ন',
                        style: const TextStyle(color: _goldenYellow, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progressPercent,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(_saffronGold),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.workspace_premium_rounded, color: _goldenYellow, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        content['completedBadge'],
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 3. Training Modules List
          const Text(
            '📚 সমস্ত প্রশিক্ষণ মডিউল (ভিডিও, অডিও ও অনুশীলন):',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 12),

          ...List.generate(modules.length, (mIndex) {
            final mod = modules[mIndex];
            final lessons = (mod['lessons'] ?? []) as List;
            final modColor = mod['color'] as Color? ?? const Color(0xFFEA580C);

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
                ],
              ),
              child: ExpansionTile(
                initiallyExpanded: mIndex == 0,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: modColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(mod['icon'] ?? Icons.play_circle_fill_rounded, color: modColor, size: 24),
                ),
                title: Text(
                  mod['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0F172A)),
                ),
                subtitle: Text(
                  mod['subtitle'],
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
                children: lessons.map<Widget>((lesson) {
                  final isDone = _completedLessons.contains(lesson['id']);

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: isDone ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDone ? const Color(0xFFBBF7D0) : const Color(0xFFE2E8F0)),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: Icon(
                        isDone ? Icons.check_circle_rounded : Icons.play_circle_outline_rounded,
                        color: isDone ? _forestGreen : modColor,
                        size: 24,
                      ),
                      title: Text(
                        lesson['title'],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isDone ? _forestGreen : const Color(0xFF1E293B),
                        ),
                      ),
                      subtitle: Text(
                        '⏱️ ${lesson['duration']} · AI ভিডিও ও অডিও',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                      onTap: () => _showLessonDetailModal(lesson, selectedLanguage, content),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLangChip(String label, String code, String activeCode) {
    final isSelected = activeCode == code;

    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        selected: isSelected,
        selectedColor: const Color(0xFFEA580C),
        labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF334155)),
        backgroundColor: const Color(0xFFF1F5F9),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onSelected: (selected) {
          if (selected) {
            ref.read(selectedLanguageProvider.notifier).state = code;
          }
        },
      ),
    );
  }
}
