import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class Conversation {
  final String id;
  final String senderName;
  final String senderRole; // 'Buyer', 'Master Artisan', 'Verified Customer'
  final String avatarUrl;
  final String lastMessage;
  final String? lastMessageTranslated;
  final String craftTag;
  final String timestamp;
  final int unreadCount;
  final bool isOnline;

  Conversation({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.avatarUrl,
    required this.lastMessage,
    this.lastMessageTranslated,
    required this.craftTag,
    required this.timestamp,
    required this.unreadCount,
    this.isOnline = true,
  });
}

final conversationsProvider = Provider<List<Conversation>>((ref) {
  final selectedLanguage = ref.watch(selectedLanguageProvider);

  if (selectedLanguage == 'bn') {
    return [
      Conversation(
        id: 'conv_saree_101',
        senderName: 'অনন্যা শর্মা (ক্রেতা - কলকাতা)',
        senderRole: 'ভেরিফায়েড ক্রেতা · কাস্টম অর্ডার',
        avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=200&q=80',
        lastMessage: 'I want 1 customized piece with blouse piece. What is your best price quote?',
        lastMessageTranslated: 'আমার ব্লাউজ পিস সহ ১টি কাস্টম শাড়ি লাগবে। আপনার সেরা মূল্য কত?',
        craftTag: 'বালুচরি সিল্ক শাড়ি',
        timestamp: '১০:২০ AM',
        unreadCount: 2,
        isOnline: true,
      ),
      Conversation(
        id: 'conv_terracotta_102',
        senderName: 'রাজেশ মেহতা (ক্রেতা - মুম্বাই)',
        senderRole: 'হস্তশিল্প সংগ্রাহক',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80',
        lastMessage: 'Can you pack the terracotta horse securely in double boxes for Mumbai shipping?',
        lastMessageTranslated: 'মুম্বাই পাঠানোর জন্য পোড়ামাটির ঘোড়াটি কি ডাবল বক্সে নিরাপদ প্যাকিং করতে পারবেন?',
        craftTag: 'বাঁকুড়া পোড়ামাটির ঘোড়া',
        timestamp: 'গতকাল',
        unreadCount: 1,
        isOnline: false,
      ),
      Conversation(
        id: 'conv_dokra_103',
        senderName: 'প্রিয়া গুপ্তা (ক্রেতা - দিল্লি)',
        senderRole: 'স্বর্ণপদক বিজয়ী ডিজাইনার',
        avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=200&q=80',
        lastMessage: 'Price offer of ₹3,200 accepted! Sending payment confirmation now.',
        lastMessageTranslated: '৩,২০০ টাকার অফার গ্রহণ করা হয়েছে! পেমেন্ট কনফার্মেশন পাঠানো হচ্ছে।',
        craftTag: 'ডোকরা পেঁচা ও অলংকার',
        timestamp: '২৮ আগস্ট',
        unreadCount: 0,
        isOnline: true,
      ),
    ];
  } else if (selectedLanguage == 'hi') {
    return [
      Conversation(
        id: 'conv_saree_101',
        senderName: 'अनन्या शर्मा (ग्राहक - कोलकाता)',
        senderRole: 'सत्यापित खरीदार · कस्टम ऑर्डर',
        avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=200&q=80',
        lastMessage: 'I want 1 customized piece with blouse piece. What is your best price quote?',
        lastMessageTranslated: 'मुझे ब्लाउज पीस के साथ १ कस्टम साड़ी चाहिए। आपकी सबसे अच्छी कीमत क्या है?',
        craftTag: 'बालूचरी सिल्क साड़ी',
        timestamp: '१०:२० AM',
        unreadCount: 2,
        isOnline: true,
      ),
      Conversation(
        id: 'conv_terracotta_102',
        senderName: 'राजेश मेहता (ग्राहक - मुंबई)',
        senderRole: 'हस्तशिल्प संग्रहकर्ता',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80',
        lastMessage: 'Can you pack the terracotta horse securely in double boxes for Mumbai shipping?',
        lastMessageTranslated: 'मुंबई शिपिंग के लिए क्या आप टेराकोटा घोड़े को डबल बॉक्स में सुरक्षित पैक कर सकते हैं?',
        craftTag: 'बांकुरा टेराकोटा घोड़ा',
        timestamp: 'कल',
        unreadCount: 1,
        isOnline: false,
      ),
    ];
  } else {
    return [
      Conversation(
        id: 'conv_saree_101',
        senderName: 'Ananya Sharma (Buyer - Kolkata)',
        senderRole: 'Verified Buyer · Custom Request',
        avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=200&q=80',
        lastMessage: 'I want 1 customized piece with blouse piece. What is your best price quote?',
        lastMessageTranslated: 'I want 1 customized piece with blouse piece. What is your best price quote?',
        craftTag: 'Baluchari Silk Saree',
        timestamp: '10:20 AM',
        unreadCount: 2,
        isOnline: true,
      ),
      Conversation(
        id: 'conv_terracotta_102',
        senderName: 'Rajesh Mehta (Buyer - Mumbai)',
        senderRole: 'Craft Collector',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80',
        lastMessage: 'Can you pack the terracotta horse securely in double boxes for Mumbai shipping?',
        lastMessageTranslated: 'Can you pack the terracotta horse securely in double boxes for Mumbai shipping?',
        craftTag: 'Bankura Terracotta Horse',
        timestamp: 'Yesterday',
        unreadCount: 1,
        isOnline: false,
      ),
    ];
  }
});
