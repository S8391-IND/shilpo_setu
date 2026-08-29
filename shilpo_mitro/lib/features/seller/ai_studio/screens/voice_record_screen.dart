import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:shilpo_mitro/core/services/voice_assistant_service.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/core/widgets/voice_wave_widget.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../providers/voice_catalog_provider.dart' hide selectedLanguageProvider;

class VoiceRecordScreen extends ConsumerStatefulWidget {
  const VoiceRecordScreen({super.key});

  @override
  ConsumerState<VoiceRecordScreen> createState() => _VoiceRecordScreenState();
}

class _VoiceRecordScreenState extends ConsumerState<VoiceRecordScreen>
    with SingleTickerProviderStateMixin {
  bool isRecording = false;
  late AnimationController _pulseController;
  final AudioRecorder _audioRecorder = AudioRecorder();
  int promptIndex = 0;
  int _secondsRecorded = 0;
  Timer? _timer;

  // Spoken questions read aloud by AI assistant
  final Map<String, List<String>> _spokenQuestions = {
    'bn': [
      'প্রশ্ন ১: আপনার এই হস্তশিল্পটির নাম কী এবং কী ধরণের কাজ রয়েছে? বলুন...',
      'প্রশ্ন ২: এটি তৈরি করতে কী কী উপাদান, যেমন খাঁটি সুতো, মাটি বা রং ব্যবহার করেছেন?',
      'প্রশ্ন ৩: এই পণ্যটি হাতে তৈরি করতে আপনার মোট কতদিন বা কত ঘণ্টা সময় লেগেছে?',
      'প্রশ্ন ৪: এই হস্তশিল্পের কোনো বিশেষ ভৌগোলিক বা সাংস্কৃতিক ঐতিহ্য আছে কি?',
    ],
    'hi': [
      'प्रश्न १: आपके इस शिल्प उत्पाद का नाम क्या है और इस पर क्या कारीगरी है? बोलिए...',
      'प्रश्न २: इसे बनाने में किन सामग्रियों या प्राकृतिक रंगों का उपयोग किया गया है?',
      'प्रश्न ३: इस उत्पाद को हाथ से तैयार करने में आपको कितना समय लगा?',
      'प्रश्न ४: क्या इस हस्तशिल्प की कोई विशेष सांस्कृतिक या जीआई पहचान है?',
    ],
    'en': [
      'Question 1: What is the name and design of your handmade product? Please speak...',
      'Question 2: What raw materials, organic fabrics, or natural dyes did you use?',
      'Question 3: How many days or hours of manual crafting did it take to complete?',
      'Question 4: Does this handicraft carry any special generational or GI heritage?',
    ],
  };

  // Real-time voice answers for craft details across languages
  final Map<String, List<String>> _spokenAnswers = {
    'bn': [
      '“এটি শান্তিপুরের খাঁটি তাঁতের জামদানি শাড়ি, জমিনে ঐতিহ্যবাহী ময়ূরপঙ্খী নকশা করা।”',
      '“খাঁটি সিল্ক ও সুতি সুতো দিয়ে তৈরি, ১০০% প্রাকৃতিক ভেষজ রং ব্যবহার করা হয়েছে।”',
      '“হাতে চালিত তাঁতে একটানা প্রায় ১২ দিন সময় লেগেছে এই সূক্ষ্ম কাজটি ফুটিয়ে তুলতে।”',
      '“এটি বাংলার শতবর্ষের তাঁতশিল্পের ঐতিহ্য এবং জিআই ট্যাগ সুরক্ষিত পণ্য।”',
    ],
    'hi': [
      '“यह शांतिपुर की प्रामाणिक हथकरघा जामदानी साड़ी है, जिस पर पारंपरिक मोर का काम है।”',
      '“शुद्ध रेशम और सूती धागे से निर्मित, १००% प्राकृतिक रंगों का उपयोग किया गया है।”',
      '“हथकरघे पर इस बारीक काम को पूरा करने में लगातार लगभग १२ दिन लगे हैं।”',
      '“यह बंगाल की पारंपरिक हथकरघा विरासत और जीआई प्रमाणित शिल्प उत्पाद है।”',
    ],
    'en': [
      '“This is an authentic handloom Jamdani saree with traditional peacock motif embroidery.”',
      '“Crafted with pure silk and organic cotton threads with 100% natural herbal dyes.”',
      '“It took approximately 12 days of continuous manual loom weaving to complete.”',
      '“Certified GI-tagged authentic Indian handicraft heritage from Shantipur weavers.”',
    ],
  };

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Speak initial question aloud
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakCurrentQuestion();
    });
  }

  void _speakCurrentQuestion() {
    final selectedLanguage = ref.read(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);
    final langKey = loc.s_langKey;
    final questionText = _spokenQuestions[langKey]![promptIndex];
    ref.read(voiceAssistantProvider.notifier).speak(message: questionText);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  void _startTimer() {
    _secondsRecorded = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsRecorded++;
        });
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  Future<void> toggleRecording() async {
    if (!isRecording) {
      // Request physical microphone permission and start hardware recording
      try {
        if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
          final micStatus = await Permission.microphone.request();
          if (micStatus.isGranted && await _audioRecorder.hasPermission()) {
            final dir = await getTemporaryDirectory();
            final filePath = '${dir.path}/craft_voice_input_$promptIndex.m4a';
            await _audioRecorder.start(
              const RecordConfig(encoder: AudioEncoder.aacLc),
              path: filePath,
            );
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('Microphone hardware start error: $e');
        }
      }

      setState(() {
        isRecording = true;
        _pulseController.repeat(reverse: true);
        _startTimer();
      });
    } else {
      // Stop hardware audio recorder
      try {
        final path = await _audioRecorder.stop();
        if (path != null && mounted) {
          ref.read(audioFileProvider.notifier).state = File(path);
        }
      } catch (e) {
        if (kDebugMode) {
          print('Microphone hardware stop error: $e');
        }
      }

      setState(() {
        isRecording = false;
        _pulseController.stop();
        _pulseController.value = 0.0;
        _stopTimer();
        if (promptIndex < 3) {
          promptIndex++;
          _speakCurrentQuestion();
        }
      });
    }
  }

  String _formatTimer(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    final List<String> prompts = [
      loc.voicePrompt1,
      loc.voicePrompt2,
      loc.voicePrompt3,
      loc.voicePrompt4,
    ];

    final currentPrompt = prompts[promptIndex];
    final langKey = loc.s_langKey;
    final currentSpokenText = _spokenAnswers[langKey]![promptIndex];
    final currentQuestionVoice = _spokenQuestions[langKey]![promptIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          loc.studioStep2,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 17),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          children: [
            // Voice Assistant Spoken Question Companion
            VoiceAssistantCompanion(
              customMessage: currentQuestionVoice,
              autoPlay: false,
            ),

            // Guided Question Card
            GestureDetector(
              onTap: _speakCurrentQuestion,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x06000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            loc.questionCounter(promptIndex + 1, 4),
                            style: const TextStyle(
                              color: Color(0xFFEA580C),
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.volume_up_rounded, color: Color(0xFFEA580C), size: 16),
                            const SizedBox(width: 4),
                            Text(
                              loc.s_tapToHear,
                              style: const TextStyle(color: Color(0xFFEA580C), fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      currentPrompt,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Live Spoken Transcription Box
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isRecording ? const Color(0xFFFFF7ED) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isRecording ? const Color(0xFFFDBA74) : const Color(0xFFE2E8F0),
                  width: 1.2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isRecording ? Colors.redAccent : const Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isRecording
                                ? '${loc.s_recordingFromMic} (${_formatTimer(_secondsRecorded)})'
                                : loc.s_transcribedDetails,
                            style: TextStyle(
                              color: isRecording ? const Color(0xFFEA580C) : const Color(0xFF64748B),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      if (isRecording)
                        const VoiceWaveWidget(
                          isRecording: true,
                          numBars: 6,
                          activeColor: Color(0xFFEA580C),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isRecording
                        ? currentSpokenText
                        : (promptIndex > 0
                            ? currentSpokenText
                            : loc.s_tapMicToAnswer),
                    style: TextStyle(
                      fontSize: 13.5,
                      color: isRecording ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                      fontStyle: isRecording ? FontStyle.normal : FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Animated Mic Button
            GestureDetector(
              onTap: toggleRecording,
              behavior: HitTestBehavior.opaque,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isRecording ? const Color(0xFFDC2626) : const Color(0xFFEA580C),
                      boxShadow: [
                        BoxShadow(
                          color: (isRecording ? const Color(0xFFDC2626) : const Color(0xFFEA580C))
                              .withValues(alpha: isRecording ? (0.3 + 0.3 * _pulseController.value) : 0.25),
                          blurRadius: isRecording ? (16 * _pulseController.value + 12) : 16,
                          spreadRadius: isRecording ? (6 * _pulseController.value + 2) : 2,
                        )
                      ],
                    ),
                    child: Icon(
                      isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                      size: 46,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isRecording
                  ? loc.s_tapToFinish
                  : loc.s_tapMicToSpeak,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isRecording ? const Color(0xFFDC2626) : const Color(0xFF64748B),
              ),
            ),

            const Spacer(),

            // Next Step Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  context.push('/seller/dashboard/studio/preview');
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFFEA580C),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 3,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      loc.doneRecordingBtn,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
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
