import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/services/voice_assistant_service.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class AiVideoLessonPlayer extends ConsumerStatefulWidget {
  final String lessonId;
  final String title;
  final String audioText;
  final String lessonType; // 'photo', 'voice', 'price', 'pack', 'chat', 'govt'
  final VoidCallback? onCompleted;

  const AiVideoLessonPlayer({
    super.key,
    required this.lessonId,
    required this.title,
    required this.audioText,
    required this.lessonType,
    this.onCompleted,
  });

  @override
  ConsumerState<AiVideoLessonPlayer> createState() => _AiVideoLessonPlayerState();
}

class _AiVideoLessonPlayerState extends ConsumerState<AiVideoLessonPlayer>
    with SingleTickerProviderStateMixin {
  late AnimationController _videoTimelineController;
  bool _isPlaying = false;
  bool _isMuted = false;
  bool _showControls = true;
  Timer? _hideControlsTimer;
  String _lastLanguage = '';

  @override
  void initState() {
    super.initState();
    _videoTimelineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );

    _videoTimelineController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _isPlaying = false);
        if (widget.onCompleted != null) {
          widget.onCompleted!();
        }
      }
    });

    // Auto-start video with audio
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _lastLanguage = ref.read(selectedLanguageProvider);
      _startPlayback();
    });
  }

  void _startPlayback() {
    setState(() => _isPlaying = true);
    _videoTimelineController.forward(from: 0.0);

    if (!_isMuted) {
      final voiceService = ref.read(voiceAssistantProvider.notifier);
      voiceService.speak(message: widget.audioText);
    }
    _resetHideControlsTimer();
  }

  void _togglePlayPause() {
    final voiceService = ref.read(voiceAssistantProvider.notifier);

    if (_isPlaying) {
      _videoTimelineController.stop();
      voiceService.stop();
      setState(() => _isPlaying = false);
    } else {
      if (_videoTimelineController.isCompleted) {
        _videoTimelineController.reset();
      }
      _videoTimelineController.forward();
      if (!_isMuted) {
        voiceService.speak(message: widget.audioText);
      }
      setState(() => _isPlaying = true);
    }
    _resetHideControlsTimer();
  }

  void _resetHideControlsTimer() {
    _hideControlsTimer?.cancel();
    setState(() => _showControls = true);
    if (_isPlaying) {
      _hideControlsTimer = Timer(const Duration(seconds: 3), () {
        if (mounted && _isPlaying) {
          setState(() => _showControls = false);
        }
      });
    }
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    _videoTimelineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedLang = ref.watch(selectedLanguageProvider);

    // If language was changed while viewing, automatically adapt audio voice-over
    if (_lastLanguage.isNotEmpty && _lastLanguage != selectedLang) {
      _lastLanguage = selectedLang;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isPlaying && !_isMuted) {
          ref.read(voiceAssistantProvider.notifier).speak(message: widget.audioText);
        }
      });
    }

    return AspectRatio(
      aspectRatio: 16 / 9.5,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: () {
            setState(() => _showControls = !_showControls);
            if (_showControls) _resetHideControlsTimer();
          },
          child: Stack(
            children: [
              // 1. AI Generated Animated Visual Simulation Canvas in Target Language
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _videoTimelineController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: AiVideoScenePainter(
                        progress: _videoTimelineController.value,
                        lessonType: widget.lessonType,
                        langCode: selectedLang,
                      ),
                    );
                  },
                ),
              ),

              // 2. Animated Subtitle Bar at Bottom of Video (Localized)
              Positioned(
                bottom: 38,
                left: 12,
                right: 12,
                child: AnimatedBuilder(
                  animation: _videoTimelineController,
                  builder: (context, child) {
                    final progress = _videoTimelineController.value;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.80),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.closed_caption_rounded, color: goldenYellow, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _getDynamicSubtitle(widget.lessonType, progress, selectedLang),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // 3. Top Video Header (AI Teacher Badge + Status)
              Positioned(
                top: 10,
                left: 12,
                right: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: saffronGold.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.smart_toy_rounded, color: goldenYellow, size: 14),
                          const SizedBox(width: 5),
                          Text(
                            _getAiTutorHeader(selectedLang),
                            style: const TextStyle(
                              color: goldenYellow,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEA580C),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _getLanguageDisplayBadge(selectedLang),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(6),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black45,
                          ),
                          icon: Icon(
                            _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          onPressed: () {
                            setState(() {
                              _isMuted = !_isMuted;
                              if (_isMuted) {
                                ref.read(voiceAssistantProvider.notifier).stop();
                              } else if (_isPlaying) {
                                ref.read(voiceAssistantProvider.notifier).speak(message: widget.audioText);
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 4. Overlay Controls (Play/Pause & Scrubber Timeline)
              if (_showControls)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.35),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(height: 20),

                        // Big Center Play/Pause Button
                        Center(
                          child: InkWell(
                            onTap: _togglePlayPause,
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: saffronGold.withValues(alpha: 0.9),
                                boxShadow: [
                                  BoxShadow(
                                    color: saffronGold.withValues(alpha: 0.5),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                          ),
                        ),

                        // Bottom Scrubber Bar & Timestamp
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: _togglePlayPause,
                                child: Icon(
                                  _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Progress Slider
                              Expanded(
                                child: AnimatedBuilder(
                                  animation: _videoTimelineController,
                                  builder: (context, child) {
                                    return SliderTheme(
                                      data: const SliderThemeData(
                                        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
                                        trackHeight: 3,
                                        activeTrackColor: saffronGold,
                                        inactiveTrackColor: Colors.white24,
                                        thumbColor: goldenYellow,
                                        overlayShape: RoundSliderOverlayShape(overlayRadius: 12),
                                      ),
                                      child: Slider(
                                        value: _videoTimelineController.value,
                                        onChanged: (val) {
                                          _videoTimelineController.value = val;
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),

                              // Time Counter
                              AnimatedBuilder(
                                animation: _videoTimelineController,
                                builder: (context, child) {
                                  final curSec = (_videoTimelineController.value * 14).toInt();
                                  return Text(
                                    '00:${curSec.toString().padLeft(2, '0')} / 00:14',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                },
                              ),
                            ],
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

  String _getLanguageDisplayBadge(String lang) {
    switch (lang) {
      case 'bn':
        return 'বাংলা';
      case 'hi':
        return 'हिन्दी';
      case 'ta':
        return 'தமிழ்';
      case 'te':
        return 'తెలుగు';
      case 'mr':
        return 'मराठी';
      case 'gu':
        return 'ગુજરાતી';
      default:
        return 'ENGLISH';
    }
  }

  String _getAiTutorHeader(String lang) {
    switch (lang) {
      case 'bn':
        return 'এআই ভিডিও শিক্ষক • ১০৮০p';
      case 'hi':
        return 'एआई वीडियो शिक्षक • १०८०p';
      case 'ta':
        return 'AI வீடியோ ஆசிரியர் • 1080p';
      case 'te':
        return 'AI వీడియో టీచర్ • 1080p';
      case 'mr':
        return 'AI व्हिडिओ शिक्षक • १०८०p';
      case 'gu':
        return 'AI વિડિઓ શિક્ષક • ૧૦૮૦p';
      default:
        return 'AI VIDEO TUTOR • 1080p HD';
    }
  }

  String _getDynamicSubtitle(String type, double progress, String lang) {
    if (type.contains('photo')) {
      if (progress < 0.35) {
        switch (lang) {
          case 'bn':
            return 'ধাপ ১: জানালার কাছে নরম প্রাকৃতিক আলোতে পণ্যটি রাখুন।';
          case 'hi':
            return 'चरण १: खिड़की के पास कोमल प्राकृतिक रोशनी में उत्पाद रखें।';
          case 'ta':
            return 'படி 1: ஜன்னல் அருகே மென்மையான இயற்கை வெளிச்சத்தில் வைக்கவும்.';
          case 'te':
            return 'దశ 1: కిటికీ దగ్గర సహజ వెలుతురులో చేతివస్తువును ఉంచండి.';
          case 'mr':
            return 'पायरी १: खिडकीजवळ नैसर्गिक सूर्यप्रकाशात वस्तू ठेवा.';
          case 'gu':
            return 'પગલું ૧: બારી પાસે કુદરતી પ્રકાશમાં વસ્તુ રાખો.';
          default:
            return 'Step 1: Place your craft in soft natural daylight near a window.';
        }
      } else if (progress < 0.70) {
        switch (lang) {
          case 'bn':
            return 'ধাপ ২: ক্যামেরা ৪৫ ডিগ্রি কোণে ধরে ফোকাস লক করুন।';
          case 'hi':
            return 'चरण २: कैमरा ४५ डिग्री कोण पर रखकर फोकस लॉक करें।';
          case 'ta':
            return 'படி 2: கேமராவை 45° கோணத்தில் வைத்து ஃபோகஸ் செய்யவும்.';
          case 'te':
            return 'దశ 2: కెమెరాను 45 డిగ్రీల కోణంలో పట్టుకుని ఫోకస్ చేయండి.';
          case 'mr':
            return 'पायरी २: कॅमेरा ४५ अंश कोनात धरून फोकस लॉक करा.';
          case 'gu':
            return 'પગલું ૨: કેમેરા ૪૫ અંશ ખૂણે રાખી ફોકસ લોક કરો.';
          default:
            return 'Step 2: Hold camera at 45° angle and tap screen to lock focus.';
        }
      } else {
        switch (lang) {
          case 'bn':
            return 'ধাপ ৩: এআই স্বয়ংক্রিয়ভাবে ব্যাকগ্রাউন্ড মুছে স্টুডিও শ্যাডো বানাবে।';
          case 'hi':
            return 'चरण ३: एआई अपने आप बैकग्राउंड हटाकर स्टूडियो शैडो बनाएगा।';
          case 'ta':
            return 'படி 3: AI தானாகவே பின்னணியை நீக்கி ஸ்டுடியோவாக மாற்றும்.';
          case 'te':
            return 'దశ 3: AI స్వయంచాలకంగా బ్యాక్‌గ్రౌండ్ తొలగించి షాడో ఇస్తుంది.';
          case 'mr':
            return 'पायरी ३: AI आपोआप पार्श्वभूमी काढून स्टुडिओ सावली देईल.';
          case 'gu':
            return 'પગલું ૩: AI આપમેળે બેકગ્રાઉન્ડ દૂર કરી સ્ટુડિયો શેડો આપશે.';
          default:
            return 'Step 3: AI automatically creates clean studio backdrop with shadows.';
        }
      }
    } else if (type.contains('voice')) {
      if (progress < 0.40) {
        switch (lang) {
          case 'bn':
            return 'মাইক বাটনে চাপ দিয়ে পণ্যের নাম ও উপকরণ বলুন।';
          case 'hi':
            return 'माइक बटन दबाकर उत्पाद का नाम और सामग्री बताएं।';
          case 'ta':
            return 'மைக் பட்டனை அழுத்தி கைவினைப் பொருளின் விவரங்களை பேசுங்கள்.';
          case 'te':
            return 'మైక్ బటన్ నొక్కి వస్తువు పేరు మరియు ముడి పదార్థాలు చెప్పండి.';
          case 'mr':
            return 'माइक बटण दाबून वस्तूचे नाव आणि साहित्य सांगा.';
          case 'gu':
            return 'માઈક બટન દબાવી વસ્તુનું નામ અને સામગ્રી બોલો.';
          default:
            return 'Press mic button and describe craft materials in your mother tongue.';
        }
      } else if (progress < 0.75) {
        switch (lang) {
          case 'bn':
            return 'এআই আপনার কথা শুনে বহুভাষী ইংরেজি বিবরণ তৈরি করে দেবে।';
          case 'hi':
            return 'एआई आपकी आवाज सुनकर अंग्रेजी और हिंदी में शानदार लिस्टिंग बनाएगा।';
          case 'ta':
            return 'AI உங்கள் பேச்சை கேட்டு ஆங்கிலத்தில் அருமையான பட்டியல் அமைக்கும்.';
          case 'te':
            return 'AI మీ మాటలను విని ఆంగ్లంలో వివరమైన వివరణను సిద్ధం చేస్తుంది.';
          case 'mr':
            return 'AI तुमचा आवाज ऐकून इंग्रजीत आकर्षक माहिती तयार करेल.';
          case 'gu':
            return 'AI તમારો અવાજ સાંભળી અંગ્રેજીમાં સુંદર લિસ્ટિંગ બનાવશે.';
          default:
            return 'AI converts your spoken words into high-converting English listings.';
        }
      } else {
        switch (lang) {
          case 'bn':
            return 'জিআই ট্যাগ ও ঐতিহ্যের বিবরণ স্বয়ংক্রিয়ভাবে যুক্ত হবে।';
          case 'hi':
            return 'जीआई टैग और विरासत की कहानी अपने आप जुड़ जाएगी।';
          case 'ta':
            return 'புவிசார் குறியீடு (GI Tag) விவரங்கள் தானாக இணையும்.';
          case 'te':
            return 'GI ట్యాగ్ మరియు సంస్కృతి వివరాలు స్వయంచాలకంగా చేర్చబడతాయి.';
          case 'mr':
            return 'GI टॅग आणि पारंपरिक वारसा आपोआप जोडला जाईल.';
          case 'gu':
            return 'GI ટેગ અને વારસાની વિગતો આપમેળે ઉમેરાશે.';
          default:
            return 'GI Tag verification and craft heritage are automatically linked.';
        }
      }
    } else if (type.contains('price')) {
      if (progress < 0.50) {
        switch (lang) {
          case 'bn':
            return 'কাঁচামালের খরচ + দৈনিক পারিশ্রমিক + ২০% লাভ যোগ করুন।';
          case 'hi':
            return 'कच्चा माल खर्च + दैनिक मजदूरी + २०% मुनाफा जोड़ें।';
          case 'ta':
            return 'மூலப்பொருள் + உழைப்புக் கூலி + 20% லாபம் சேர்க்கவும்.';
          case 'te':
            return 'ముడిసరుకు ఖర్చు + రోజువారీ కూలీ + 20% లాభం జోడించండి.';
          case 'mr':
            return 'कच्चा माल + मजुरी + २०% नफा एकत्र करा.';
          case 'gu':
            return 'કાચો માલ + મજૂરી + ૨૦% નફો ઉમેરો.';
          default:
            return 'Formula: Raw Material Cost + Labor Wage + 25% Profit.';
        }
      } else {
        switch (lang) {
          case 'bn':
            return 'সবুজ জোনের মধ্যে প্রাইসিং গেজ সেট করে লাভ নিশ্চিত করুন।';
          case 'hi':
            return 'ग्रीन जोन में कांटा रखकर अपना उचित मुनाफा तय करें।';
          case 'ta':
            return 'பச்சை மண்டலத்தில் முள்ளை வைத்து நியாயமான விலையை தேர்வு செய்யவும்.';
          case 'te':
            return 'సరసమైన ధర కోసం గ్రీన్ జోన్‌లో ముల్లును ఉంచండి.';
          case 'mr':
            return 'हिरव्या पट्ट्यात काटा ठेवून योग्य नफा निश्चित करा.';
          case 'gu':
            return 'લીલા ઝોનમાં કાંટો રાખી યોગ્ય નફો નક્કી કરો.';
          default:
            return 'Ensure needle stays in the Green Zone for fair market success.';
        }
      }
    } else {
      if (progress < 0.50) {
        switch (lang) {
          case 'bn':
            return 'বাবল র‍্যাপ ও মজবুত প্যাকেজিংয়ে পণ্যটি সুরক্ষিত করুন।';
          case 'hi':
            return 'बबल रैप और मजबूत डिब्बे में वस्तु को सुरक्षित पैक करें।';
          case 'ta':
            return 'பப்பில் ரேப் மற்றும் உறுதியான பெட்டியில் பேக் செய்யவும்.';
          case 'te':
            return 'బబుల్ ర్యాప్ మరియు గట్టి డబ్బాలో వస్తువును ప్యాక్ చేయండి.';
          case 'mr':
            return 'बबल रॅप आणि मजबूत बॉक्समध्ये वस्तू सुरक्षित पॅक करा.';
          case 'gu':
            return 'બબલ રેપ અને મજબૂત બોક્સમાં સુરક્ષિત પેક કરો.';
          default:
            return 'Secure craft using 3-layer bubble wrap & double boxing.';
        }
      } else {
        switch (lang) {
          case 'bn':
            return 'শিপিং লেবেল লাগিয়ে কুরিয়ারের কাছে হ্যান্ডওভার করুন।';
          case 'hi':
            return 'शिपिंग लेबल चिपकाकर डिलीवरी पार्टनर को सौंपें।';
          case 'ta':
            return 'ஷிப்பிங் லேபிளை ஒட்டி கூரியரிடம் ஒப்படைக்கவும்.';
          case 'te':
            return 'షిప్పింగ్ లేబుల్ అతికించి డెలివరీ భాగస్వామికి ఇవ్వండి.';
          case 'mr':
            return 'शिपिंग लेबल चिकटवून डिलिव्हरी पार्टनरला द्या.';
          case 'gu':
            return 'શિપિંગ લેબલ લગાવી ડિલિવરી પાર્ટનરને સોંપો.';
          default:
            return 'Apply shipping barcode and handover to pickup partner.';
        }
      }
    }
  }
}

class AiVideoScenePainter extends CustomPainter {
  final double progress;
  final String lessonType;
  final String langCode;

  AiVideoScenePainter({
    required this.progress,
    required this.lessonType,
    required this.langCode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Studio Stage Background Gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF090D16)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    if (lessonType.contains('photo')) {
      _drawPhotographyScene(canvas, size, w, h);
    } else if (lessonType.contains('voice')) {
      _drawVoiceScene(canvas, size, w, h);
    } else if (lessonType.contains('price')) {
      _drawPricingScene(canvas, size, w, h);
    } else {
      _drawPackagingScene(canvas, size, w, h);
    }
  }

  void _drawPhotographyScene(Canvas canvas, Size size, double w, double h) {
    // 1. Window Sun Rays (Left side)
    final sunRayPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          goldenYellow.withValues(alpha: 0.35 * (1 - (progress * 0.4))),
          Colors.transparent,
        ],
        begin: Alignment.topLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, w * 0.7, h));

    final sunPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.45, 0)
      ..lineTo(w * 0.65, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(sunPath, sunRayPaint);

    // 2. Center Terracotta Vase Craft
    final vaseX = w * 0.5;
    final vaseY = h * 0.52;

    // Contact Grounding Drop Shadow
    final shadowScale = 1.0 + (math.sin(progress * math.pi * 2) * 0.05);
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(vaseX, vaseY + 45), width: 90 * shadowScale, height: 18),
      shadowPaint,
    );

    // Terracotta Vase body
    final vasePaint = Paint()..color = const Color(0xFFC75B39);
    canvas.drawOval(Rect.fromCenter(center: Offset(vaseX, vaseY + 10), width: 70, height: 75), vasePaint);
    canvas.drawRect(Rect.fromCenter(center: Offset(vaseX, vaseY - 30), width: 26, height: 35), vasePaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(vaseX, vaseY - 48), width: 34, height: 10), Paint()..color = const Color(0xFFA54527));

    // Golden Tribal Inscriptions on vase
    final tribalPaint = Paint()
      ..color = goldenYellow.withValues(alpha: 0.8)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(vaseX - 25, vaseY + 10), Offset(vaseX + 25, vaseY + 10), tribalPaint);

    // 3. Floating Smartphone Camera Framing Grid
    final phoneScale = 0.9 + (math.sin(progress * math.pi) * 0.1);
    final phoneX = w * 0.5;
    final phoneY = h * 0.5;

    // Phone Frame
    final framePaint = Paint()
      ..color = saffronGold.withValues(alpha: 0.85)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final phoneRect = Rect.fromCenter(center: Offset(phoneX, phoneY), width: 140 * phoneScale, height: 140 * phoneScale);
    canvas.drawRRect(RRect.fromRectAndRadius(phoneRect, const Radius.circular(16)), framePaint);

    // Rule of Thirds Dotted Grid
    final gridPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(phoneRect.left + phoneRect.width / 3, phoneRect.top), Offset(phoneRect.left + phoneRect.width / 3, phoneRect.bottom), gridPaint);
    canvas.drawLine(Offset(phoneRect.left + (phoneRect.width * 2 / 3), phoneRect.top), Offset(phoneRect.left + (phoneRect.width * 2 / 3), phoneRect.bottom), gridPaint);

    // 4. AI Studio Laser Sweep Line (Phase 2 & 3)
    if (progress > 0.4) {
      final sweepY = phoneRect.top + ((progress - 0.4) / 0.6 * phoneRect.height);
      final laserPaint = Paint()
        ..shader = const LinearGradient(
          colors: [Colors.transparent, goldenYellow, Colors.white, goldenYellow, Colors.transparent],
        ).createShader(Rect.fromLTWH(phoneRect.left, sweepY - 2, phoneRect.width, 4))
        ..strokeWidth = 3.0;
      canvas.drawLine(Offset(phoneRect.left, sweepY), Offset(phoneRect.right, sweepY), laserPaint);
    }
  }

  void _drawVoiceScene(Canvas canvas, Size size, double w, double h) {
    final cx = w * 0.5;
    final cy = h * 0.48;

    // 1. Ripple Voice Waveform Rings
    for (int i = 1; i <= 3; i++) {
      final ringProgress = (progress * 3 + (i * 0.3)) % 1.0;
      final ringPaint = Paint()
        ..color = saffronGold.withValues(alpha: (1 - ringProgress) * 0.45)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(Offset(cx, cy), 35 + (ringProgress * 65), ringPaint);
    }

    // 2. Center Mic Glowing Node
    final micPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFEA580C), Color(0xFFC2410C)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 30));
    canvas.drawCircle(Offset(cx, cy), 30, micPaint);
    canvas.drawCircle(Offset(cx, cy), 30, Paint()..color = Colors.white30..strokeWidth = 2..style = PaintingStyle.stroke);

    // 3. Neural AI Translation Particles
    final random = math.Random(12);
    final particlePaint = Paint()..color = goldenYellow;
    for (int i = 0; i < 15; i++) {
      final angle = (i / 15) * math.pi * 2 + (progress * math.pi * 2);
      final dist = 40 + (random.nextDouble() * 50 * progress);
      final px = cx + math.cos(angle) * dist;
      final py = cy + math.sin(angle) * dist;
      canvas.drawCircle(Offset(px, py), 2.5, particlePaint);
    }
  }

  void _drawPricingScene(Canvas canvas, Size size, double w, double h) {
    final cx = w * 0.5;
    final cy = h * 0.52;

    // 1. Semi-Circular Price Gauge Meter
    final gaugeRect = Rect.fromCenter(center: Offset(cx, cy), width: 150, height: 150);

    final trackPaint = Paint()
      ..color = Colors.white12
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(gaugeRect, math.pi, math.pi, false, trackPaint);

    // Red -> Yellow -> Green Zones
    final greenZonePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFF10B981)],
      ).createShader(gaugeRect)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(gaugeRect, math.pi, math.pi, false, greenZonePaint);

    // 2. Animated Gauge Needle
    final needleAngle = math.pi + (progress.clamp(0.0, 1.0) * math.pi * 0.78);
    final needleEnd = Offset(cx + math.cos(needleAngle) * 55, cy + math.sin(needleAngle) * 55);

    final needlePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, cy), needleEnd, needlePaint);
    canvas.drawCircle(Offset(cx, cy), 6, Paint()..color = saffronGold);

    // 3. Price Display in Center
    final priceVal = (500 + (progress * 950)).toInt();
    final tp = TextPainter(
      text: TextSpan(
        text: '₹$priceVal',
        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - (tp.width / 2), cy + 12));
  }

  void _drawPackagingScene(Canvas canvas, Size size, double w, double h) {
    final cx = w * 0.5;
    final cy = h * 0.5;

    // 1. 3D Parcel Box Illustration
    final boxPaint = Paint()..color = const Color(0xFFD97706);
    final boxRect = Rect.fromCenter(center: Offset(cx, cy), width: 80, height: 70);
    canvas.drawRRect(RRect.fromRectAndRadius(boxRect, const Radius.circular(8)), boxPaint);

    // Box Tape Seal
    final tapePaint = Paint()..color = const Color(0xFFB45309)..strokeWidth = 12;
    canvas.drawLine(Offset(cx, boxRect.top), Offset(cx, boxRect.bottom), tapePaint);

    // Barcode Shipping Label
    final labelRect = Rect.fromCenter(center: Offset(cx + 16, cy - 8), width: 28, height: 20);
    canvas.drawRect(labelRect, Paint()..color = Colors.white);
    final barPaint = Paint()..color = Colors.black..strokeWidth = 1.5;
    canvas.drawLine(Offset(labelRect.left + 4, labelRect.top + 4), Offset(labelRect.left + 4, labelRect.bottom - 4), barPaint);
    canvas.drawLine(Offset(labelRect.left + 8, labelRect.top + 4), Offset(labelRect.left + 8, labelRect.bottom - 4), barPaint);
    canvas.drawLine(Offset(labelRect.left + 14, labelRect.top + 4), Offset(labelRect.left + 14, labelRect.bottom - 4), barPaint);
    canvas.drawLine(Offset(labelRect.left + 20, labelRect.top + 4), Offset(labelRect.left + 20, labelRect.bottom - 4), barPaint);

    // Animated Delivery Truck Silhouette passing
    if (progress > 0.6) {
      final truckX = w * (progress - 0.6) * 2.5;
      final truckPaint = Paint()..color = const Color(0xFF10B981);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(truckX, h - 28, 45, 18), const Radius.circular(4)), truckPaint);
      canvas.drawCircle(Offset(truckX + 10, h - 10), 4, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(truckX + 35, h - 10), 4, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant AiVideoScenePainter oldDelegate) => true;
}
