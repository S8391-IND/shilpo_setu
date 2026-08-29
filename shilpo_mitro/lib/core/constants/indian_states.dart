class IndianState {
  final String nameEn;
  final String nameBn;
  final String nameHi;
  final bool isUnionTerritory;

  const IndianState({
    required this.nameEn,
    required this.nameBn,
    required this.nameHi,
    this.isUnionTerritory = false,
  });

  String getLocalizedName(String language) {
    if (language.toLowerCase().contains('bengali') || language == 'বাংলা') {
      return '$nameEn ($nameBn)';
    } else if (language.toLowerCase().contains('hindi') || language == 'हिन्दी') {
      return '$nameEn ($nameHi)';
    }
    return nameEn;
  }
}

class IndianStates {
  static const List<IndianState> all = [
    // 28 States
    IndianState(nameEn: 'Andhra Pradesh', nameBn: 'অন্ধ্রপ্রদেশ', nameHi: 'आंध्र प्रदेश'),
    IndianState(nameEn: 'Arunachal Pradesh', nameBn: 'অরুণাচল প্রদেশ', nameHi: 'अरुणाचल प्रदेश'),
    IndianState(nameEn: 'Assam', nameBn: 'আসাম', nameHi: 'असम'),
    IndianState(nameEn: 'Bihar', nameBn: 'বিহার', nameHi: 'बिहार'),
    IndianState(nameEn: 'Chhattisgarh', nameBn: 'ছত্তিশগড়', nameHi: 'छत्तीसगढ़'),
    IndianState(nameEn: 'Goa', nameBn: 'গোয়া', nameHi: 'गोवा'),
    IndianState(nameEn: 'Gujarat', nameBn: 'গুজরাট', nameHi: 'गुजरात'),
    IndianState(nameEn: 'Haryana', nameBn: 'হরিয়ানা', nameHi: 'हरियाणा'),
    IndianState(nameEn: 'Himachal Pradesh', nameBn: 'হিমাচল প্রদেশ', nameHi: 'हिमाचल प्रदेश'),
    IndianState(nameEn: 'Jharkhand', nameBn: 'ঝাড়খণ্ড', nameHi: 'झारखंड'),
    IndianState(nameEn: 'Karnataka', nameBn: 'কর্ণাটক', nameHi: 'कर्नाटक'),
    IndianState(nameEn: 'Kerala', nameBn: 'কেরালা', nameHi: 'केरल'),
    IndianState(nameEn: 'Madhya Pradesh', nameBn: 'মধ্যপ্রদেশ', nameHi: 'मध्य प्रदेश'),
    IndianState(nameEn: 'Maharashtra', nameBn: 'মহারাষ্ট্র', nameHi: 'महाराष्ट्र'),
    IndianState(nameEn: 'Manipur', nameBn: 'মণিপুর', nameHi: 'मणिपुर'),
    IndianState(nameEn: 'Meghalaya', nameBn: 'মেঘালয়', nameHi: 'मेघालय'),
    IndianState(nameEn: 'Mizoram', nameBn: 'মিজোরাম', nameHi: 'मिजोरम'),
    IndianState(nameEn: 'Nagaland', nameBn: 'নাগাল্যান্ড', nameHi: 'नागालैंड'),
    IndianState(nameEn: 'Odisha', nameBn: 'ওড়িশা', nameHi: 'ओडिशा'),
    IndianState(nameEn: 'Punjab', nameBn: 'পাঞ্জাব', nameHi: 'पंजाब'),
    IndianState(nameEn: 'Rajasthan', nameBn: 'রাজস্থান', nameHi: 'राजस्थान'),
    IndianState(nameEn: 'Sikkim', nameBn: 'সিকিম', nameHi: 'सिक्किम'),
    IndianState(nameEn: 'Tamil Nadu', nameBn: 'তামিলনাড়ু', nameHi: 'तमिलनाडु'),
    IndianState(nameEn: 'Telangana', nameBn: 'তেলেঙ্গানা', nameHi: 'तेलंगाना'),
    IndianState(nameEn: 'Tripura', nameBn: 'ত্রিপুরা', nameHi: 'त्रिपुरा'),
    IndianState(nameEn: 'Uttar Pradesh', nameBn: 'উত্তরপ্রদেশ', nameHi: 'उत्तर प्रदेश'),
    IndianState(nameEn: 'Uttarakhand', nameBn: 'উত্তরাখণ্ড', nameHi: 'उत्तराखंड'),
    IndianState(nameEn: 'West Bengal', nameBn: 'পশ্চিমবঙ্গ', nameHi: 'पश्चिम बंगाल'),

    // 8 Union Territories
    IndianState(nameEn: 'Andaman and Nicobar Islands', nameBn: 'আন্দামান ও নিকোবর দ্বীপপুঞ্জ', nameHi: 'अंडमान और निकोबार', isUnionTerritory: true),
    IndianState(nameEn: 'Chandigarh', nameBn: 'চণ্ডীগড়', nameHi: 'चंडीगढ़', isUnionTerritory: true),
    IndianState(nameEn: 'Dadra and Nagar Haveli and Daman and Diu', nameBn: 'দাদরা ও নগর হাভেলি এবং দমন ও দিউ', nameHi: 'दादरा और नगर हवेली', isUnionTerritory: true),
    IndianState(nameEn: 'Delhi (NCT)', nameBn: 'দিল্লি (এনসিটি)', nameHi: 'दिल्ली (एनसीटी)', isUnionTerritory: true),
    IndianState(nameEn: 'Jammu and Kashmir', nameBn: 'জম্মু ও কাশ্মীর', nameHi: 'जम्मू और कश्मीर', isUnionTerritory: true),
    IndianState(nameEn: 'Ladakh', nameBn: 'লাদাখ', nameHi: 'लद्दाख', isUnionTerritory: true),
    IndianState(nameEn: 'Lakshadweep', nameBn: 'লক্ষদ্বীপ', nameHi: 'लक्षद्वीप', isUnionTerritory: true),
    IndianState(nameEn: 'Puducherry', nameBn: 'পুদুচেরি', nameHi: 'पुडुचेरी', isUnionTerritory: true),
  ];

  static List<String> get stateNamesEn => all.map((s) => s.nameEn).toList();
}
