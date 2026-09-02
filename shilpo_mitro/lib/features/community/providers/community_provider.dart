import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/artisan_team_model.dart';

// --- SAMPLE POSTS ---
class CommunityPostItem {
  final String id;
  final String authorName;
  final String authorBadge;
  final String timeAgo;
  final String tag;
  final String tagType; // 'bulk_order', 'success', 'scheme', 'raw_materials', 'tips'
  final String contentBn;
  final String contentEn;
  final int likes;
  final int comments;
  final bool isLiked;
  final List<String> images;

  const CommunityPostItem({
    required this.id,
    required this.authorName,
    required this.authorBadge,
    required this.timeAgo,
    required this.tag,
    required this.tagType,
    required this.contentBn,
    required this.contentEn,
    this.likes = 0,
    this.comments = 0,
    this.isLiked = false,
    this.images = const [],
  });

  CommunityPostItem copyWith({
    int? likes,
    int? comments,
    bool? isLiked,
  }) {
    return CommunityPostItem(
      id: id,
      authorName: authorName,
      authorBadge: authorBadge,
      timeAgo: timeAgo,
      tag: tag,
      tagType: tagType,
      contentBn: contentBn,
      contentEn: contentEn,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      isLiked: isLiked ?? this.isLiked,
      images: images,
    );
  }
}

// State notifier for community posts
class CommunityNotifier extends StateNotifier<List<CommunityPostItem>> {
  CommunityNotifier()
      : super([
          const CommunityPostItem(
            id: 'post_1',
            authorName: 'রামেশ্বরী দেবী',
            authorBadge: 'মাস্টার তাঁতি (শান্তিপুর)',
            timeAgo: '২ ঘণ্টা আগে',
            tag: '🏭 বৃহৎ অর্ডার সহযোগী প্রয়োজন',
            tagType: 'bulk_order',
            contentBn:
                'আমাদের শান্তিপুর রেশম তাঁতি সংঘকে একটি সরকারি টেক্সটাইল মেলা থেকে ৪০০টি জামদানি ও বালুচরি ওড়নার বাল্ক অর্ডার দেওয়া হয়েছে। আমাদের সাথে আরও ৩ জন অভিজ্ঞ তাঁতি যোগ দিতে পারেন। প্রতি পিসে ₹৯০০ মজুরি প্রদান করা হবে।',
            contentEn:
                'Our Shantipur Silk Guild received a bulk order for 400 Jamdani scarves for the National Handloom Expo. Looking for 3 more master weavers to collaborate with. Payout is ₹900 per piece.',
            likes: 48,
            comments: 15,
          ),
          const CommunityPostItem(
            id: 'post_2',
            authorName: 'অনিল কর্মকার',
            authorBadge: 'টেরাকোটা শিল্পী (পাঁচমুড়া, বাঁকুড়া)',
            timeAgo: '৪ ঘণ্টা আগে',
            tag: '📦 কাঁচামাল যৌথ ক্রয় (৩০% সাশ্রয়)',
            tagType: 'raw_materials',
            contentBn:
                'আসন্ন দীপাবলির জন্য বাঁকুড়া নদীর বিশেষ পলিমাটি এবং প্রাকৃতিক পোড়া রঙের পাইকারি ট্রাক আসছে। যারা যারা গ্রুপে একসাথে মাটি অর্ডার করবেন তারা পাইকারি ৩০% কমে পাবেন। এখনই ইনবক্সে নাম জানান।',
            contentEn:
                'Bulk raw clay and kiln materials are arriving for festival production. Join our group purchase to save 30% on raw material costs. Contact me to join.',
            likes: 62,
            comments: 23,
          ),
          const CommunityPostItem(
            id: 'post_3',
            authorName: 'সুজয় পাল',
            authorBadge: 'ডোকরা ধাতু ঢালাই শিল্পী (বিকনা)',
            timeAgo: '৬ ঘণ্টা আগে',
            tag: '🌟 দলগত উৎপাদনের সাফল্য',
            tagType: 'success',
            contentBn:
                'আমাদের ৬ জনের ডোকরা দল গত মাসে শিল্প মিত্র প্ল্যাটফর্মের মাধ্যমে ১২০০টি ব্রাস হস্তশিল্পের এক্সপোর্ট অর্ডার একসাথে সম্পন্ন করে ₹৩,২০,০০০ টাকা আয় করেছি! একা এটা কোনোভাবেই সম্ভব ছিল না। জয় কারিগর!',
            contentEn:
                'Our 6-member Dhokra artisan team successfully fulfilled a 1,200 piece B2B export order together via Shilpo Mitro, earning ₹3.2 Lakhs! Collective power is the future.',
            likes: 112,
            comments: 31,
          ),
          const CommunityPostItem(
            id: 'post_4',
            authorName: 'মৌসুমী মণ্ডল',
            authorBadge: 'নকশী কাঁথা শিল্পী (বোলপুর)',
            timeAgo: '১ দিন আগে',
            tag: '📢 সরকারি ঋণ ও অনুদান',
            tagType: 'scheme',
            contentBn:
                'পিএম বিশ্বকর্মা প্রকল্পে হস্তশিল্প দলের জন্য ৩ লক্ষ টাকা পর্যন্ত জামানতবিহীন স্বল্প সুদের ঋণের ফর্ম পূরণ শুরু হয়েছে। যেকোনো সহায়তার জন্য আমাদের সমবায়ের সাথে যোগাযোগ করতে পারেন।',
            contentEn:
                'PM Vishwakarma collateral-free enterprise loan up to ₹3 Lakhs is now open for artisan self-help groups and guilds.',
            likes: 85,
            comments: 19,
          ),
        ]);

  void toggleLike(String postId) {
    state = [
      for (final post in state)
        if (post.id == postId)
          post.copyWith(
            isLiked: !post.isLiked,
            likes: post.isLiked ? post.likes - 1 : post.likes + 1,
          )
        else
          post
    ];
  }

  void addPost({
    required String authorName,
    required String authorBadge,
    required String tag,
    required String tagType,
    required String content,
  }) {
    final newPost = CommunityPostItem(
      id: 'post_',
      authorName: authorName,
      authorBadge: authorBadge,
      timeAgo: 'এইমাত্র',
      tag: tag,
      tagType: tagType,
      contentBn: content,
      contentEn: content,
      likes: 0,
      comments: 0,
    );
    state = [newPost, ...state];
  }
}

final communityPostsProvider =
    StateNotifierProvider<CommunityNotifier, List<CommunityPostItem>>(
  (ref) => CommunityNotifier(),
);

// --- TEAMS / GUILDS PROVIDER ---
class ArtisanTeamsNotifier extends StateNotifier<List<ArtisanTeam>> {
  ArtisanTeamsNotifier()
      : super([
          const ArtisanTeam(
            id: 'team_1',
            name: 'শান্তিপুর রেশম তাঁতি সংঘ (Shantipur Handloom Guild)',
            craftType: 'তাঁত ও টেক্সটাইল',
            district: 'নদিয়া / শান্তিপুর',
            state: 'পশ্চিমবঙ্গ',
            leaderName: 'রামেশ্বরী দেবী',
            memberCount: 14,
            monthlyCapacity: 500,
            activeProjectsCount: 2,
            rating: 4.9,
            description:
                'ঐতিহ্যবাহী জামদানি, শান্তিপুরী ও বালুচরি রেশম শাড়ি ও ওড়না তৈরির জন্য ১৪ জন অভিজ্ঞ তাঁতির দল। বৃহৎ ও রপ্তানি অর্ডারের জন্য বিশেষ দক্ষ।',
            skills: ['জামদানি বুনন', 'জালা নকশা', 'রেশম সুতো ডাইং', 'মান নিয়ন্ত্রণ'],
            avatarEmoji: '🧶',
          ),
          const ArtisanTeam(
            id: 'team_2',
            name: 'বাঁকুড়া পঞ্চমুড়া টেরাকোটা ফেডারেশন',
            craftType: 'পোড়ামাটি ও মৃৎশিল্প',
            district: 'বাঁকুড়া',
            state: 'পশ্চিমবঙ্গ',
            leaderName: 'অনিল কর্মকার',
            memberCount: 18,
            monthlyCapacity: 4000,
            activeProjectsCount: 3,
            rating: 4.8,
            description:
                'জিআই সার্টিফায়েড বাঁকুড়ার মাটির ঘোড়া, উৎসবের প্রদীপ এবং আধুনিক টেরাকোটা হোম ডেকোর তৈরির সুসংগঠিত দল।',
            skills: ['মাটি প্রস্তুতকরণ', 'হাতে খোদাই', 'কাঠের ভাঁটি পোড়ানো', 'নিরাপদ প্যাকেজিং'],
            avatarEmoji: '🏺',
          ),
          const ArtisanTeam(
            id: 'team_3',
            name: 'বিকনা ডোকরা শিল্পী যৌথ সমবায়',
            craftType: 'ধাতব ঢালাই ও ডোকরা',
            district: 'বাঁকুড়া',
            state: 'পশ্চিমবঙ্গ',
            leaderName: 'সুজয় পাল',
            memberCount: 9,
            monthlyCapacity: 800,
            activeProjectsCount: 1,
            rating: 4.9,
            description:
                'হারিয়ে যাওয়া মোমের ছাঁচ (Lost-wax casting) পদ্ধতিতে খাঁটি পিতলের লোকশিল্প ও মূর্তির ঐতিহ্যবাহী যৌথ কর্মশালা।',
            skills: ['মোমের নকশা', 'কাদামাটির মোল্ড', 'পিতল গলানো', 'অ্যান্টিক পলিশ'],
            avatarEmoji: '⚒️',
          ),
          const ArtisanTeam(
            id: 'team_4',
            name: 'শান্তিনিকেতন লেদার ও হস্তশিল্প ক্লাস্টার',
            craftType: 'চামড়ার খোদাই ও বাটিক',
            district: 'বীরভূম',
            state: 'পশ্চিমবঙ্গ',
            leaderName: 'কাবেরী দাস',
            memberCount: 12,
            monthlyCapacity: 1200,
            activeProjectsCount: 2,
            rating: 4.7,
            description:
                'শান্তিনিকেতনী বাটিক ব্যাগ, পার্স এবং হস্তনির্মিত আনুষঙ্গিক পণ্যের নারী কারিগর স্বনির্ভর দল।',
            skills: ['বাটিক প্রিন্ট', 'ভেজিটেবল ট্যানিং', 'হাতের সূচিকর্ম', 'ফিনিশিং'],
            avatarEmoji: '👜',
          ),
        ]);

  void createTeam(ArtisanTeam team) {
    state = [team, ...state];
  }
}

final artisanTeamsProvider =
    StateNotifierProvider<ArtisanTeamsNotifier, List<ArtisanTeam>>(
  (ref) => ArtisanTeamsNotifier(),
);

// --- BULK PRODUCTION GROUP PROJECTS PROVIDER ---
class GroupProjectsNotifier extends StateNotifier<List<GroupProject>> {
  GroupProjectsNotifier()
      : super([
          const GroupProject(
            id: 'proj_diwali_diyas',
            title: 'দীপাবলি মেগা অর্ডার: ২৫০০টি ডিজাইনার টেরাকোটা প্রদীপ',
            clientName: 'ফেব্রিক ও হেরিটেজ এম্পোরিয়াম, দিল্লি (B2B Purchase Order)',
            craftCategory: 'পোড়ামাটি ও মৃৎশিল্প',
            totalUnits: 2500,
            claimedUnits: 1800,
            unitPrice: 75,
            totalValue: 187500,
            deadline: '১৫ দিন বাকি (২০ সেপ্টেম্বর)',
            description:
                'উৎসবের জন্য ২৫০০টি হাতে নকশা করা টেরাকোটা মাটির প্রদীপের বৃহৎ কর্পোরেট অর্ডার। কারিগররা তাদের উৎপাদন ক্ষমতা অনুযায়ী কোটা বেছে নিতে পারেন। সম্মিলিতভাবে কাঁচামাল কেনায় ২৫% সাশ্রয় হবে।',
            teamName: 'বাঁকুড়া পঞ্চমুড়া টেরাকোটা ফেডারেশন',
            requiredArtisans: 6,
            joinedArtisans: 4,
            rawMaterialSavingsPercent: 25.0,
            contributors: [
              ProjectArtisanQuota(artisanName: 'অনিল কর্মকার', location: 'পাঁচমুড়া', unitsClaimed: 800, payout: 60000, status: 'Ready for QC'),
              ProjectArtisanQuota(artisanName: 'বিমল পাল', location: 'বিষ্ণুপুর', unitsClaimed: 500, payout: 37500, status: 'Working'),
              ProjectArtisanQuota(artisanName: 'তপন সূত্রধর', location: 'সোনমুখী', unitsClaimed: 300, payout: 22500, status: 'Working'),
              ProjectArtisanQuota(artisanName: 'রতন দাস', location: 'বাঁকুড়া', unitsClaimed: 200, payout: 15000, status: 'Working'),
            ],
            status: 'open',
          ),
          const GroupProject(
            id: 'proj_jamdani_dupattas',
            title: 'জাতীয় টেকক্সটাইল মেলা: ৪০০টি হাতে বোনা সুতির জামদানি ওড়না',
            clientName: 'ন্যাশনাল হ্যান্ডলুম ডেভেলপমেন্ট বোর্ড (NHDC Bulk Tender)',
            craftCategory: 'তাঁত ও টেক্সটাইল',
            totalUnits: 400,
            claimedUnits: 280,
            unitPrice: 900,
            totalValue: 360000,
            deadline: '২৫ দিন বাকি (৩০ সেপ্টেম্বর)',
            description:
                '১০০% খাঁটি সুতোয় হস্তচালিত তাঁতে বোনা ফুলের মোটিফ জামদানি ওড়নার যৌথ প্রকল্প। রেশম ও সুতো কেন্দ্রীয়ভাবে শান্তিপুরে পাইকারি দরে সরবরাহ করা হবে।',
            teamName: 'শান্তিপুর রেশম তাঁতি সংঘ',
            requiredArtisans: 5,
            joinedArtisans: 3,
            rawMaterialSavingsPercent: 30.0,
            contributors: [
              ProjectArtisanQuota(artisanName: 'রামেশ্বরী দেবী', location: 'শান্তিপুর', unitsClaimed: 120, payout: 108000, status: 'Working'),
              ProjectArtisanQuota(artisanName: 'গৌতম দেবনাথ', location: 'ফুলিয়া', unitsClaimed: 100, payout: 90000, status: 'Working'),
              ProjectArtisanQuota(artisanName: 'অলোক দাস', location: 'রানাঘাট', unitsClaimed: 60, payout: 54000, status: 'Working'),
            ],
            status: 'open',
          ),
          const GroupProject(
            id: 'proj_dhokra_elephants',
            title: 'রপ্তানি কনসাইনমেন্ট: ১০০০টি পিতলের ডোকরা ট্রাইবাল ফিগারিন',
            clientName: 'ইন্ডিয়ান ক্রাফটস গ্লোবাল এক্সপোর্ট, জার্মানি',
            craftCategory: 'ধাতব ঢালাই ও ডোকরা',
            totalUnits: 1000,
            claimedUnits: 1000,
            unitPrice: 450,
            totalValue: 450000,
            deadline: '১০ দিন বাকি (১৫ সেপ্টেম্বর)',
            description:
                'আন্তর্জাতিক প্রদর্শনীর জন্য ১০০০টি ডোকরা হাতির অর্ডার। সব কোটা পূর্ণ হয়েছে। এখন যৌথভাবে ফিনিশিং এবং এক্সপোর্ট প্যাকিং চলছে।',
            teamName: 'বিকনা ডোকরা শিল্পী যৌথ সমবায়',
            requiredArtisans: 6,
            joinedArtisans: 6,
            rawMaterialSavingsPercent: 20.0,
            contributors: [
              ProjectArtisanQuota(artisanName: 'সুজয় পাল', location: 'বিকনা', unitsClaimed: 300, payout: 135000, status: 'Ready for QC'),
              ProjectArtisanQuota(artisanName: 'কার্তিক কর্মকার', location: 'বিকনা', unitsClaimed: 250, payout: 112500, status: 'Completed'),
              ProjectArtisanQuota(artisanName: 'মহাদেব পাল', location: 'বাঁকুড়া', unitsClaimed: 200, payout: 90000, status: 'Completed'),
              ProjectArtisanQuota(artisanName: 'জগদীশ কর্মকার', location: 'ছাতনা', unitsClaimed: 250, payout: 112500, status: 'Working'),
            ],
            status: 'in_progress',
          ),
        ]);

  void claimQuota({
    required String projectId,
    required String artisanName,
    required String location,
    required int unitsToClaim,
  }) {
    state = [
      for (final p in state)
        if (p.id == projectId)
          _updateProjectQuota(p, artisanName, location, unitsToClaim)
        else
          p
    ];
  }

  GroupProject _updateProjectQuota(
    GroupProject p,
    String artisanName,
    String location,
    int unitsToClaim,
  ) {
    final newClaimed = (p.claimedUnits + unitsToClaim).clamp(0, p.totalUnits);
    final newContributors = List<ProjectArtisanQuota>.from(p.contributors);
    newContributors.add(
      ProjectArtisanQuota(
        artisanName: artisanName,
        location: location,
        unitsClaimed: unitsToClaim,
        payout: unitsToClaim * p.unitPrice,
        status: 'Working',
      ),
    );

    return GroupProject(
      id: p.id,
      title: p.title,
      clientName: p.clientName,
      craftCategory: p.craftCategory,
      totalUnits: p.totalUnits,
      claimedUnits: newClaimed,
      unitPrice: p.unitPrice,
      totalValue: p.totalValue,
      deadline: p.deadline,
      description: p.description,
      teamName: p.teamName,
      requiredArtisans: p.requiredArtisans,
      joinedArtisans: p.joinedArtisans + 1,
      rawMaterialSavingsPercent: p.rawMaterialSavingsPercent,
      contributors: newContributors,
      status: newClaimed >= p.totalUnits ? 'in_progress' : p.status,
    );
  }

  void addProject(GroupProject project) {
    state = [project, ...state];
  }
}

final groupProjectsProvider =
    StateNotifierProvider<GroupProjectsNotifier, List<GroupProject>>(
  (ref) => GroupProjectsNotifier(),
);

// --- ARTISAN DIRECTORY PROVIDER ---
final artisanDirectoryProvider = Provider<List<ArtisanProfileItem>>((ref) {
  return const [
    ArtisanProfileItem(
      id: 'art_1',
      name: 'রামেশ্বরী দেবী',
      craft: 'তাঁত ও রেশম বুনন',
      district: 'শান্তিপুর',
      state: 'পশ্চিমবঙ্গ',
      experienceYears: 24,
      rating: 4.9,
      completedOrders: 184,
      avatarEmoji: '👩‍🎨',
    ),
    ArtisanProfileItem(
      id: 'art_2',
      name: 'অনিল কর্মকার',
      craft: 'টেরাকোটা ও মৃৎশিল্প',
      district: 'পাঁচমুড়া, বাঁকুড়া',
      state: 'পশ্চিমবঙ্গ',
      experienceYears: 18,
      rating: 4.8,
      completedOrders: 230,
      avatarEmoji: '👨‍🎨',
    ),
    ArtisanProfileItem(
      id: 'art_3',
      name: 'সুজয় পাল',
      craft: 'ডোকরা ধাতু ঢালাই',
      district: 'বিকনা, বাঁকুড়া',
      state: 'পশ্চিমবঙ্গ',
      experienceYears: 15,
      rating: 4.9,
      completedOrders: 142,
      avatarEmoji: '👨‍🏭',
    ),
    ArtisanProfileItem(
      id: 'art_4',
      name: 'কাবেরী দাস',
      craft: 'বাটিক ও লেদার ক্রাফট',
      district: 'শান্তিনিকেতন',
      state: 'পশ্চিমবঙ্গ',
      experienceYears: 12,
      rating: 4.7,
      completedOrders: 98,
      avatarEmoji: '👩‍🎨',
    ),
    ArtisanProfileItem(
      id: 'art_5',
      name: 'বিমল চন্দ্র পাল',
      craft: 'কাঠের ভাস্কর্য ও পুতুল',
      district: 'নতুনগ্রাম, বর্ধমান',
      state: 'পশ্চিমবঙ্গ',
      experienceYears: 22,
      rating: 4.8,
      completedOrders: 175,
      avatarEmoji: '🪵',
    ),
  ];
});
