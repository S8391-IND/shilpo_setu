import 'dart:async';
import 'dart:io' show File, Platform, Process;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../localization/app_localizations.dart';
import '../../features/onboarding/providers/onboarding_provider.dart';

class VoiceAssistantState {
  final bool isSpeaking;
  final String currentMessage;
  final bool autoVoiceEnabled;

  const VoiceAssistantState({
    this.isSpeaking = false,
    this.currentMessage = '',
    this.autoVoiceEnabled = true,
  });

  VoiceAssistantState copyWith({
    bool? isSpeaking,
    String? currentMessage,
    bool? autoVoiceEnabled,
  }) {
    return VoiceAssistantState(
      isSpeaking: isSpeaking ?? this.isSpeaking,
      currentMessage: currentMessage ?? this.currentMessage,
      autoVoiceEnabled: autoVoiceEnabled ?? this.autoVoiceEnabled,
    );
  }
}

class VoiceAssistantNotifier extends StateNotifier<VoiceAssistantState> {
  final Ref ref;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterTts _flutterTts = FlutterTts();
  final Dio _dio = Dio(
    BaseOptions(
      headers: {
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
        'Referer': 'https://translate.google.com/',
      },
      responseType: ResponseType.bytes,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
    ),
  );

  bool _isInitialized = false;
  int _speechSequence = 0;

  /// English/ASCII: 1 byte per char in URL → 180 chars safe.
  /// Indic scripts: ~9 bytes per char in URL (ন → %E0%A6%A8).
  /// 55 Indic chars × 9 = ~495 bytes → total URL ~600 chars → safe.
  static const int _maxChunkEnglish = 180;
  static const int _maxChunkIndic = 55;

  int _maxChunkForLang(String langCode) =>
      langCode == 'en' ? _maxChunkEnglish : _maxChunkIndic;

  VoiceAssistantNotifier(this.ref) : super(const VoiceAssistantState()) {
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.setReleaseMode(ReleaseMode.stop);

      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.50);

      if (!kIsWeb) {
        try {
          await _flutterTts.awaitSpeakCompletion(true);
        } catch (_) {}
      }

      _isInitialized = true;
    } catch (e) {
      if (kDebugMode) print('Audio Player Init Error: $e');
    }
  }

  String _getStreamLanguageCode(AppLoc loc) {
    switch (loc.lang) {
      case AppLang.bn: return 'bn';
      case AppLang.hi: return 'hi';
      case AppLang.ta: return 'ta';
      case AppLang.te: return 'te';
      case AppLang.mr: return 'mr';
      case AppLang.gu: return 'gu';
      case AppLang.kn: return 'kn';
      case AppLang.od: return 'or';
      case AppLang.pa: return 'pa';
      case AppLang.en: return 'en';
    }
  }

  List<String> _localeCandidates(String langCode) {
    switch (langCode) {
      case 'bn': return ['bn-IN', 'bn-BD', 'bn', 'hi-IN', 'en-IN'];
      case 'hi': return ['hi-IN', 'hi', 'en-IN'];
      case 'ta': return ['ta-IN', 'ta-LK', 'ta', 'en-IN'];
      case 'te': return ['te-IN', 'te', 'en-IN'];
      case 'mr': return ['mr-IN', 'mr', 'hi-IN', 'en-IN'];
      case 'gu': return ['gu-IN', 'gu', 'hi-IN', 'en-IN'];
      case 'kn': return ['kn-IN', 'kn', 'en-IN'];
      case 'or': return ['or-IN', 'or', 'od-IN', 'hi-IN', 'en-IN'];
      case 'pa': return ['pa-IN', 'pa-Guru-IN', 'pa', 'hi-IN', 'en-IN'];
      default:   return ['en-IN', 'en-US', 'en-GB', 'en'];
    }
  }

  void toggleAutoVoice() {
    state = state.copyWith(autoVoiceEnabled: !state.autoVoiceEnabled);
  }

  // ---------------------------------------------------------------------
  // PUBLIC SPEAK METHOD
  // ---------------------------------------------------------------------
  Future<void> speak({required String message, int durationSeconds = 7}) async {
    _speechSequence++;
    final currentSeq = _speechSequence;

    await _stopEngines();

    state = state.copyWith(isSpeaking: true, currentMessage: message);

    try {
      if (!_isInitialized) await _initAudio();

      final selectedLanguage = ref.read(selectedLanguageProvider);
      final loc = AppLoc(selectedLanguage);
      final langCode = _getStreamLanguageCode(loc);

      final cleanText = _sanitize(message);
      if (cleanText.isEmpty) {
        if (mounted) state = state.copyWith(isSpeaking: false);
        return;
      }

      final maxChunk = _maxChunkForLang(langCode);
      final chunks = _chunkText(cleanText, maxChunk);

      if (kDebugMode) {
        print('Voice: lang=$langCode, maxChunk=$maxChunk, '
            'chunks=${chunks.length}, textLen=${cleanText.length}');
      }

      bool ok = false;

      if (kIsWeb) {
        // 1. First try browser Web Speech API if matching voice is available
        ok = await _speakOnWeb(cleanText, langCode, currentSeq);
        // 2. Fallback to HD Google TTS chunked streaming if no voice exists or if Web Speech failed
        if (!ok && currentSeq == _speechSequence) {
          if (kDebugMode) print('Voice: Falling back to Google TTS chunk streaming for $langCode');
          ok = await _streamChunksWeb(chunks, langCode, currentSeq);
        }
      } else {
        // 1. Native chunked download & play
        ok = await _streamChunksNative(chunks, langCode, currentSeq);
        // 2. Native OS TTS fallback
        if (!ok && currentSeq == _speechSequence) {
          ok = await _speakWithLocalTts(cleanText, langCode, currentSeq);
        }
      }

      if (kDebugMode && !ok) {
        print('VoiceAssistant: all playback strategies failed for "$langCode"');
      }
    } catch (e) {
      if (kDebugMode) print('VoiceAssistant speak error: $e');
    }

    if (mounted && currentSeq == _speechSequence) {
      state = state.copyWith(isSpeaking: false);
    }
  }

  // ---------------------------------------------------------------------
  // WEB STREAMING: UrlSource with client=gtx / tw-ob
  // ---------------------------------------------------------------------
  Future<bool> _streamChunksWeb(
      List<String> chunks, String langCode, int seq) async {
    for (var i = 0; i < chunks.length; i++) {
      if (seq != _speechSequence || !mounted) return false;
      final url = _ttsUrl(chunks[i], langCode, i, chunks.length);

      // Safety: reject URLs over browser limit
      if (url.length > 1900) {
        if (kDebugMode) print('Voice: URL too long (${url.length} chars), skipping');
        return false;
      }

      try {
        final completer = Completer<bool>();
        StreamSubscription? completeSub;
        StreamSubscription? stateSub;

        completeSub = _audioPlayer.onPlayerComplete.listen((_) {
          if (!completer.isCompleted) completer.complete(true);
        });

        stateSub = _audioPlayer.onPlayerStateChanged.listen((s) {
          if (s == PlayerState.completed && !completer.isCompleted) {
            completer.complete(true);
          }
        });

        await _audioPlayer.play(UrlSource(url));

        final finished = await completer.future.timeout(
          Duration(seconds: _estimateSeconds(chunks[i]) + 5),
          onTimeout: () => false,
        );

        await completeSub.cancel();
        await stateSub.cancel();

        if (!finished && i == 0) {
          return false;
        }
      } catch (e) {
        if (kDebugMode) print('Web stream chunk $i error: $e');
        return false;
      }
    }
    return true;
  }

  // ---------------------------------------------------------------------
  // WEB SPEECH API: Native browser speech synthesis
  // ---------------------------------------------------------------------
  Future<bool> _speakOnWeb(String text, String langCode, int seq) async {
    try {
      final candidates = _localeCandidates(langCode);
      String? matchedLocale;
      Map<String, String>? matchedVoice;

      // Wait for Chrome to load network voices (Indic voices are async)
      await Future.delayed(const Duration(milliseconds: 300));

      try {
        final voices = await _flutterTts.getVoices;
        if (voices is List && voices.isNotEmpty) {
          for (final c in candidates) {
            if (matchedLocale != null) break;
            final cl = c.toLowerCase();
            final prefix = cl.split('-').first;

            for (final v in voices) {
              if (v is! Map) continue;
              final vLang = (v['lang'] ?? v['locale'] ?? '')
                  .toString()
                  .toLowerCase()
                  .replaceAll('_', '-');
              final vName = (v['name'] ?? v['voiceURI'] ?? '').toString();

              if (vLang == cl || vLang.startsWith('$prefix-') || vLang == prefix) {
                matchedLocale = c;
                if (vName.isNotEmpty) {
                  matchedVoice = {'name': vName, 'locale': c};
                }
                break;
              }
            }
          }
        }
      } catch (_) {}

      // If no matching voice exists in browser for Indic language, return false
      // to let chunked Google TTS streaming play it
      if (matchedLocale == null && langCode != 'en') {
        if (kDebugMode) {
          print('Web Speech: No native voice found for "$langCode", delegating to Google TTS');
        }
        return false;
      }

      final chosenLocale = matchedLocale ?? candidates.first;

      if (seq != _speechSequence || !mounted) return false;

      if (matchedVoice != null) {
        try {
          await _flutterTts.setVoice(matchedVoice);
        } catch (_) {}
      }

      await _flutterTts.setLanguage(chosenLocale);
      await _flutterTts.setSpeechRate(0.48);
      await _flutterTts.speak(text);
      await Future.delayed(Duration(seconds: _estimateSeconds(text) + 1));
      return true;
    } catch (e) {
      if (kDebugMode) print('Web TTS Error: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------
  // NATIVE STREAMING: dio download + DeviceFileSource / MediaPlayer
  // ---------------------------------------------------------------------
  Future<bool> _streamChunksNative(
      List<String> chunks, String langCode, int seq) async {
    bool playedAny = false;
    for (var i = 0; i < chunks.length; i++) {
      if (seq != _speechSequence || !mounted) return playedAny;
      try {
        final url = _ttsUrl(chunks[i], langCode, i, chunks.length);
        final response = await _dio.get(url);

        final contentType =
            response.headers.value('content-type')?.toLowerCase() ?? '';
        final data = response.data;
        if (response.statusCode != 200 ||
            data == null ||
            (data as List<int>).length < 512 ||
            !contentType.contains('audio')) {
          return playedAny;
        }
        if (seq != _speechSequence) return playedAny;

        final tempDir = await getTemporaryDirectory();
        final audioFile = File(
            '${tempDir.path}/shilpo_voice_${langCode}_${seq}_$i.mp3');
        await audioFile.writeAsBytes(data);

        bool chunkPlayed = false;
        try {
          final completer = Completer<void>();
          late StreamSubscription sub;
          sub = _audioPlayer.onPlayerComplete.listen((_) {
            if (!completer.isCompleted) completer.complete();
            sub.cancel();
          });

          await _audioPlayer.play(DeviceFileSource(audioFile.path));
          chunkPlayed = true;

          await completer.future.timeout(
            Duration(seconds: _estimateSeconds(chunks[i]) + 5),
            onTimeout: () {
              sub.cancel();
            },
          );
        } catch (e) {
          if (kDebugMode) print('AudioPlayer chunk $i error: $e');
        }

        if (!chunkPlayed && !kIsWeb && Platform.isWindows) {
          try {
            final safePath = audioFile.path.replaceAll(r'\\', '/');
            final sleepSecs = _estimateSeconds(chunks[i]) + 1;
            await Process.run('powershell', [
              '-NoProfile',
              '-Command',
              'Add-Type -AssemblyName presentationCore; '
                  '\$p = New-Object system.windows.media.mediaplayer; '
                  '\$p.Open("$safePath"); \$p.Play(); '
                  'Start-Sleep -Seconds $sleepSecs; \$p.Close();',
            ]);
            chunkPlayed = true;
          } catch (e) {
            if (kDebugMode) print('Windows direct player error: $e');
          }
        }

        if (!chunkPlayed) return playedAny;
        playedAny = true;
      } catch (e) {
        if (kDebugMode) print('HD voice chunk $i exception: $e');
        return playedAny;
      }
    }
    return playedAny;
  }

  // ---------------------------------------------------------------------
  // LOCAL NATIVE TTS FALLBACK
  // ---------------------------------------------------------------------
  Future<bool> _speakWithLocalTts(String text, String langCode, int seq) async {
    try {
      final candidates = _localeCandidates(langCode);
      String chosen = candidates.first;

      for (final c in candidates) {
        try {
          if (await _flutterTts.isLanguageAvailable(c) == true) {
            chosen = c;
            break;
          }
        } catch (_) {}
      }

      if (seq != _speechSequence || !mounted) return false;

      await _flutterTts.setLanguage(chosen);
      await _flutterTts.speak(text);
      await Future.delayed(Duration(seconds: _estimateSeconds(text) + 1));
      return true;
    } catch (e) {
      if (kDebugMode) print('Local TTS error ($langCode): $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------
  String _ttsUrl(String chunk, String lang, int idx, int total) {
    final q = Uri.encodeComponent(chunk);
    return 'https://translate.google.com/translate_tts'
        '?ie=UTF-8&client=gtx&tl=$lang&q=$q'
        '&total=$total&idx=$idx&textlen=${chunk.length}';
  }

  static final RegExp _emojiPattern = RegExp(
    r'[\u2190-\u2BFF\uFE0F\u2000-\u200F]|[\u{1F000}-\u{1FAFF}]',
    unicode: true,
  );

  String _sanitize(String message) => message
      .replaceAll(_emojiPattern, '')
      .replaceAll('“', '')
      .replaceAll('”', '')
      .replaceAll('"', '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  List<String> _chunkText(String text, int maxChars) {
    if (text.length <= maxChars) return [text];

    final chunks = <String>[];
    final sentences = text.split(RegExp(r'(?<=[।.!?;])\s*'));
    var current = StringBuffer();

    void flush() {
      final s = current.toString().trim();
      if (s.isNotEmpty) chunks.add(s);
      current = StringBuffer();
    }

    for (var sentence in sentences) {
      sentence = sentence.trim();
      if (sentence.isEmpty) continue;

      if (sentence.length > maxChars) {
        flush();
        var part = StringBuffer();
        for (final word in sentence.split(' ')) {
          if (part.length + word.length + 1 > maxChars) {
            chunks.add(part.toString().trim());
            part = StringBuffer();
          }
          part.write('$word ');
        }
        final rest = part.toString().trim();
        if (rest.isNotEmpty) chunks.add(rest);
      } else if (current.length + sentence.length + 1 > maxChars) {
        flush();
        current.write('$sentence ');
      } else {
        current.write('$sentence ');
      }
    }
    flush();
    return chunks;
  }

  int _estimateSeconds(String text) =>
      (text.length / 11).ceil().clamp(3, 90);

  Future<void> _stopEngines() async {
    try {
      await _audioPlayer.stop();
      await _flutterTts.stop();
    } catch (_) {}
  }

  Future<void> stop() async {
    _speechSequence++;
    await _stopEngines();
    if (mounted) state = state.copyWith(isSpeaking: false);
  }

  @override
  void dispose() {
    _speechSequence++;
    _audioPlayer.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  // --- CONTEXTUAL VOICE SCRIPTS FOR ALL 10 INDIC LANGUAGES ---
  String getDashboardGuidance(AppLoc loc) {
    switch (loc.lang) {
      case AppLang.bn: return 'নমস্কার কারিগর ভাই! এটি আপনার ড্যাশবোর্ড। নতুন পণ্য বিক্রির জন্য তুলতে কমলা রঙের এআই স্টুডিও বাটনে চাপ দিন।';
      case AppLang.hi: return 'नमस्ते शिल्पकार भाई! यह आपका डैशबोर्ड है। नया उत्पाद जोड़ने के लिए नारंगी एআই स्टूडियो बटन दबाएं।';
      case AppLang.ta: return 'வணக்கம் கைவினைஞரே! புதிய தயாரிப்பைச் சேர்க்க AI ஸ்டுடியோ பொத்தானை அழுத்தவும்.';
      case AppLang.te: return 'నమస్కారం కళాకారుడా! కొత్త ఉత్పత్తిని జోడించడానికి AI స్టూడియో బటన్‌ను నొక్కండి.';
      case AppLang.mr: return 'नमस्कार कारागीर मित्रा! नवीन उत्पादन जोडण्यासाठी केशरी AI स्टुडिओ बटण दाबा.';
      case AppLang.gu: return 'નમસ્તે કારીગર મિત્ર! નવી પ્રોડક્ટ ઉમેરવા માટે AI સ્ટુડિયો બટન દબાવો.';
      case AppLang.kn: return 'ನಮಸ್ಕಾರ ಕುಶಲಕರ್ಮಿಗಳೇ! ಹೊಸ ಉತ್ಪನ್ನ ಸೇರಿಸಲು AI ಸ್ಟುಡಿಯೊ ಬಟನ್ ಒತ್ತಿ.';
      case AppLang.od: return 'ନମସ୍କାର କାରିଗର ଭାଇ! ନୂଆ ଉତ୍ପାଦ ଯୋଡ଼ିବାକୁ AI ଷ୍ଟୁଡିଓ ବଟନ ଦବାନ୍ତୁ।';
      case AppLang.pa: return 'ਸਤ ਸ੍ਰੀ ਅਕਾਲ ਕਾਰੀਗਰ! ਨਵਾਂ ਉਤਪਾਦ ਜੋੜਨ ਲਈ AI ਸਟੂਡੀਓ ਬਟਨ ਦਬਾਓ।';
      case AppLang.en: return 'Welcome Artisan! This is your dashboard. Tap the AI Studio button to list your craft.';
    }
  }

  String getCameraGuidance(AppLoc loc) {
    switch (loc.lang) {
      case AppLang.bn: return 'আপনার হস্তশিল্পটি ফ্রেমের ঠিক মাঝখানে রাখুন। তারপর ছবি তুলতে নিচের গোল হলুদ বাটনে চাপ দিন।';
      case AppLang.hi: return 'अपने शिल्प उत्पाद को फ्रेम के बीच में रखें। फिर फोटो खींचने के लिए नीचे दिए गए गोल बटन को दबाएं।';
      case AppLang.ta: return 'தயாரிப்பை சட்டத்தின் மையத்தில் வைக்கவும். படம் எடுக்க வட்ட பொத்தானை அழுத்தவும்.';
      case AppLang.te: return 'ఉత్పత్తిని ఫ్రేమ్ మధ్యలో ఉంచండి. ఫోటో తీయడానికి రౌండ్ బటన్‌ను నొక్కండి.';
      case AppLang.mr: return 'तुमचे उत्पादन फ्रेमच्या मध्यभागी ठेवा आणि फोटो काढण्यासाठी खालील बटण दाबा.';
      case AppLang.gu: return 'તમારા ઉત્પાદનને ફ્રેમની વચ્ચે રાખો અને ફોટો લેવા માટે નીચેનું બટન દબાવો.';
      case AppLang.kn: return 'ನಿಮ್ಮ ಕರಕುಶಲ ವಸ್ತುವನ್ನು ಫ್ರೇಮ್ ಮಧ್ಯದಲ್ಲಿ ಇರಿಸಿ. ಫೋಟೋ ತೆಗೆಯಲು ಕೆಳಗಿನ ಬಟನ್ ಒತ್ತಿ.';
      case AppLang.od: return 'ଆପଣଙ୍କ ହସ୍ତଶିଳ୍ପକୁ ଫ୍ରେମ ମଝିରେ ରଖନ୍ତୁ। ଫଟୋ ଉଠାଇବାକୁ ତଳେ ଥିବା ବଟନ ଦବାନ୍ତୁ।';
      case AppLang.pa: return 'ਆਪਣੀ ਕਲਾਕ੍ਰਿਤੀ ਨੂੰ ਫਰੇਮ ਦੇ ਵਿਚਕਾਰ ਰੱਖੋ। ਫੋਟੋ ਲੈਣ ਲਈ ਹੇਠਾਂ ਦਿੱਤਾ ਬਟਨ ਦਬਾਓ।';
      case AppLang.en: return 'Place your handmade craft in the center of the frame and tap the shutter button to take a photo.';
    }
  }

  String getImageEnhanceGuidance(AppLoc loc) {
    switch (loc.lang) {
      case AppLang.bn: return 'এআই আপনার ছবির ব্যাকগ্রাউন্ড ও আলো সুন্দর করেছে। নিচের ব্যাকগ্রাউন্ড পছন্দ করে পরের ধাপ বাটনে চাপুন।';
      case AppLang.hi: return 'AI ने आपके उत्पाद की फोटो साफ और सुंदर बना दी है। बैकग्राउंड चुनकर अगला कदम दबाएं।';
      case AppLang.ta: return 'AI உங்கள் தயாரிப்பு படத்தை மேம்படுத்தியுள்ளது. பின்னணியைத் தேர்ந்தெடுத்து அடுத்தது அழுத்தவும்.';
      case AppLang.te: return 'AI మీ ఉత్పత్తి ఫోటోను మెరుగుపరించింది. నేపథ్యాన్ని ఎంచుకుని తదుపరి నొక్కండి.';
      case AppLang.mr: return 'AI ने तुमच्या उत्पादनाचा फोटो आकर्षक बनवला आहे. पुढील पायरीवर जाण्यासाठी बटण दाबा.';
      case AppLang.gu: return 'AI એ તમારા ઉત્પાદનનો ફોટો સુંદર બનાવ્યો છે. બેકગ્રાઉંડ પસંદ કરી આગળ વધો.';
      case AppLang.kn: return 'AI ನಿಮ್ಮ ಉತ್ಪನ್ನದ ಫೋಟೋವನ್ನು ಸುಧಾರಿಸಿದೆ. ಹಿನ್ನೆಲೆ ಆಯ್ಕೆ ಮಾಡಿ ಮುಂದೆ ಒತ್ತಿ.';
      case AppLang.od: return 'AI ଆପଣଙ୍କ ଉତ୍ପାଦର ଫଟୋକୁ ସୁନ୍ଦର କରିଛି। ବ୍ଯାକଗ୍ରାଉଣ୍ଡ ବାଛି ପରବର୍ତ୍ତୀ ଦବାନ୍ତୁ।';
      case AppLang.pa: return 'AI ਨੇ ਤੁਹਾਡੇ ਉਤਪਾਦ ਦੀ ਫੋਟੋ ਸੁੰਦਰ ਬਣਾ ਦਿੱਤੀ ਹੈ। ਬੈਕਗ੍ਰਾਊਂਡ ਚੁਣ ਕੇ ਅੱਗੇ ਵਧੋ।';
      case AppLang.en: return 'AI has enhanced your product photo. Select a background and tap Next for voice description.';
    }
  }

  String getVoiceRecordGuidance(AppLoc loc) {
    switch (loc.lang) {
      case AppLang.bn: return 'এখন আমাকে আপনার পণ্য সম্পর্কে বলুন। মাইক বাটনে চাপ দিয়ে বলুন এটি কী, কী দিয়ে তৈরি এবং কয়দিন সময় লেগেছে।';
      case AppLang.hi: return 'अब मुझे अपने उत्पाद के बारे में बताएं। माइक बटन दबाकर बोलें यह क्या है और कैसे बना है।';
      case AppLang.ta: return 'இப்போது உங்கள் தயாரிப்பைப் பற்றி பேசுங்கள். மைக் பொத்தானை அழுத்தி விவரங்களைச் சொல்லுங்கள்.';
      case AppLang.te: return 'ఇప్పుడు మీ ఉత్పత్తి గురించి మాట్లాడండి. మైక్ బటన్ నొక్కి వివరాలు చెప్పండి.';
      case AppLang.mr: return 'आता माइक बटण दाबून तुमच्या उत्पादनाचे नाव आणि माहिती सांगा.';
      case AppLang.gu: return 'હવે તમારા ઉત્પાદન વિશે જણાવો. માઈક બટન દબાવી વિગતો બોલો.';
      case AppLang.kn: return 'ಈಗ ನಿಮ್ಮ ಉತ್ಪನ್ನದ ಬಗ್ಗೆ ಹೇಳಿ. ಮೈಕ್ ಬಟನ್ ಒತ್ತಿ ವಿವರಗಳನ್ನು ಹೇಳಿ.';
      case AppLang.od: return 'ବର୍ତ୍ତମାନ ଆପଣଙ୍କ ଉତ୍ପାଦ ବିଷୟରେ କୁହନ୍ତୁ। ମାଇକ ବଟନ ଦବାଇ ବିବରଣୀ କୁହନ୍ତୁ।';
      case AppLang.pa: return 'ਹੁਣ ਆਪਣੇ ਉਤਪਾਦ ਬਾਰੇ ਦੱਸੋ। ਮਾਈਕ ਬਟਨ ਦਬਾ ਕੇ ਵੇਰਵੇ ਬੋਲੋ।';
      case AppLang.en: return 'Now tell me about your craft. Tap the mic button and speak what it is and materials used.';
    }
  }

  String getListingPreviewGuidance(AppLoc loc) {
    switch (loc.lang) {
      case AppLang.bn: return 'আপনার পণ্যের নাম ও বিবরণ এআই তৈরি করেছে। এটি শুনতে স্পিকার বাটনে চাপুন অথবা মূল্য নির্ধারণে যান।';
      case AppLang.hi: return 'आपके उत्पाद का विवरण AI ने तैयार कर दिया है। इसे सुनने के लिए स्पीकर बटन दबाएं या मूल्य तय करें।';
      case AppLang.ta: return 'உங்கள் தயாரிப்பு விவரங்களை AI தயார் செய்துள்ளது. கேட்க ஸ்பீக்கரை அழுத்தவும்.';
      case AppLang.te: return 'మీ ఉత్పత్తి వివరాలు సిద్ధమయ్యాయి. వినడానికి స్పీకర్ నొక్కండి లేదా ధర నిర్ణయించండి.';
      case AppLang.mr: return 'AI ने तुमच्या उत्पादनाचे वर्णन तयार केले आहे. ऐकण्यासाठी स्पीकर दाबा.';
      case AppLang.gu: return 'AI એ તમારા ઉત્પાદનનું વર્ણન તૈયાર કર્યું છે. સાંભળવા સ્પીકર દબાવો.';
      case AppLang.kn: return 'AI ನಿಮ್ಮ ಉತ್ಪನ್ನ ವಿವರಣೆ ಸಿದ್ಧಪಡಿಸಿದೆ. ಕೇಳಲು ಸ್ಪೀಕರ್ ಒತ್ತಿ.';
      case AppLang.od: return 'AI ଆପଣଙ୍କ ଉତ୍ପାଦର ବିବରଣୀ ପ୍ରସ୍ତୁତ କରିଛି। ଶୁଣିବାକୁ ସ୍ପିକର ଦବାନ୍ତୁ।';
      case AppLang.pa: return 'AI ਨੇ ਤੁਹਾਡੇ ਉਤਪਾਦ ਦਾ ਵੇਰਵਾ ਤਿਆਰ ਕੀਤਾ ਹੈ। ਸੁਣਨ ਲਈ ਸਪੀਕਰ ਦਬਾਓ।';
      case AppLang.en: return 'Your product listing is generated. Tap the speaker to listen or proceed to set fair pricing.';
    }
  }

  String getPriceGuidance(AppLoc loc) {
    switch (loc.lang) {
      case AppLang.bn: return 'এআই আপনার শ্রম ও উপাদানের খরচ মিলিয়ে একটি ভালো বাজার মূল্য হিসাব করেছে। লাইভ বিক্রির জন্য প্রকাশ করুন বাটনে চাপুন।';
      case AppLang.hi: return 'AI ने आपकी मेहनत और सामग्री के आधार पर सही मूल्य तय किया है। लाइव बेचने के लिए प्रकाशित करें बटन दबाएं।';
      case AppLang.ta: return 'AI நியாயமான சந்தை விலையை பரிந்துரைத்துள்ளது. விற்க வெளியிடு பொத்தானை அழுத்தவும்.';
      case AppLang.te: return 'AI సరసమైన ధరను సూచించింది. అమ్మକానికి పెట్టడానికి ప్రచురించు నొక్కండి.';
      case AppLang.mr: return 'AI ने योग्य बाजार मूल्य ठरवले आहे. विक्रीसाठी प्रकाशित करा बटण दाबा.';
      case AppLang.gu: return 'AI એ યોગ્ય બજાર કિંમત નક્કી કરી છે. વેચાણ માટે પ્રકાશિત કરો બટન દબાવો.';
      case AppLang.kn: return 'AI ಸರಿಯಾದ ಮಾರುಕಟ್ಟೆ ಬೆಲೆ ನಿರ್ಧರಿಸಿದೆ. ಮಾರಾಟಕ್ಕೆ ಪ್ರಕಟಿಸು ಒತ್ತಿ.';
      case AppLang.od: return 'AI ଉଚିତ ବଜାର ମୂଲ୍ୟ ନିର୍ଧାରଣ କରିଛି। ବିକ୍ରୟ ପାଇଁ ପ୍ରକାଶ କରନ୍ତୁ ଦବାନ୍ତୁ।';
      case AppLang.pa: return 'AI ਨੇ ਉਚਿਤ ਮਾਰਕੀਟ ਕੀਮਤ ਤੈਅ ਕੀਤੀ ਹੈ। ਵੇਚਣ ਲਈ ਪ੍ਰਕਾਸ਼ਿਤ ਕਰੋ ਬਟਨ ਦਬਾਓ।';
      case AppLang.en: return 'AI calculated a fair market price that ensures good profit. Tap Publish to make it live for buyers.';
    }
  }

  String getOrdersGuidance(AppLoc loc) {
    switch (loc.lang) {
      case AppLang.bn: return 'এখানে আপনার আসা সমস্ত ক্রেতার অর্ডার দেখতে পাবেন। নতুন অর্ডার আসলে তা দ্রুত প্যাকিং করে পাঠিয়ে দিন।';
      case AppLang.hi: return 'यहाँ आप ग्राहकों के सभी ऑर्डर देख सकते हैं। नए ऑर्डर आते ही उन्हें तैयार करके भेजें।';
      case AppLang.ta: return 'வாடிக்கையாளர் ஆர்டர்களை இங்கே காணலாம். புதிய ஆர்டர்களை விரைவாக பேக் செய்து அனுப்புங்கள்.';
      case AppLang.te: return 'కొనుగోలుదారుల ఆర్డర్లు ఇక్కడ చూడవచ్చు. కొత్త ఆర్డర్లను త్వరగా ప్యాక్ చేసి పంపండి.';
      case AppLang.mr: return 'ग्राहकांचे सर्व ऑर्डर येथे पहा. नवीन ऑर्डर लवकर पॅक करून पाठवा.';
      case AppLang.gu: return 'ગ્રાહકોના તમામ ઓર્ડર અહીં જુઓ. નવા ઓર્ડર ઝડપથી ਪૅક કરીને મોકલો.';
      case AppLang.kn: return 'ಗ್ರಾಹಕರ ಎಲ್ಲ ಆರ್ಡರ್‌ಗಳನ್ನು ಇಲ್ಲಿ ನೋಡಿ. ಹೊಸ ಆರ್ಡರ್ ಬೇಗ ಪ್ಯಾಕ್ ಮಾಡಿ ಕಳಿಸಿ.';
      case AppLang.od: return 'ଗ୍ରାହକଙ୍କ ସବୁ ଅର୍ଡର ଏଠାରେ ଦେଖନ୍ତୁ। ନୂଆ ଅର୍ଡର ଶୀଘ୍ର ପ୍ୟାକ କରି ପଠାନ୍ତୁ।';
      case AppLang.pa: return 'ਗਾਹਕਾਂ ਦੇ ਸਾਰੇ ਆਰਡਰ ਇੱਥੇ ਦੇਖੋ। ਨਵੇਂ ਆਰਡਰ ਜਲਦੀ ਪੈਕ ਕਰਕੇ ਭੇਜੋ।';
      case AppLang.en: return 'Here you can view all incoming buyer orders. Pack and ship newly received orders promptly.';
    }
  }
}

final voiceAssistantProvider =
    StateNotifierProvider<VoiceAssistantNotifier, VoiceAssistantState>((ref) {
  return VoiceAssistantNotifier(ref);
});
