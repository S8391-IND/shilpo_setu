import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../providers/community_provider.dart';
import '../widgets/create_group_project_dialog.dart';
import '../widgets/create_team_dialog.dart';
import 'group_project_detail_screen.dart';
import 'create_post_screen.dart';

class CommunityFeedScreen extends ConsumerStatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  ConsumerState<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends ConsumerState<CommunityFeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
                onPressed: () => context.pop(),
              )
            : null,
        title: Row(
          children: [
            const Text('🤝', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              loc.isBengali ? 'কারিগর সমাজ ও যৌথ উৎপাদন' : 'Artisan Community & Co-op',
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Color(0xFF334155)),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: const Color(0xFFEA580C),
          indicatorWeight: 3,
          labelColor: const Color(0xFFEA580C),
          unselectedLabelColor: const Color(0xFF64748B),
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
          tabs: [
            Tab(text: loc.isBengali ? '💬 আলোচনা ফিড' : '💬 Feed'),
            Tab(text: loc.isBengali ? '🏭 বৃহৎ যৌথ উৎপাদন' : '🏭 Bulk Orders'),
            Tab(text: loc.isBengali ? '👥 কারিগর দল ও সংঘ' : '👥 Teams & Guilds'),
            Tab(text: loc.isBengali ? '🤝 সহযোগী কারিগর' : '🤝 Find Partners'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFeedTab(loc),
          _buildBulkProductionTab(loc),
          _buildTeamsTab(loc),
          _buildArtisansDirectoryTab(loc),
        ],
      ),
      floatingActionButton: _buildFab(loc),
    );
  }

  Widget? _buildFab(AppLoc loc) {
    return FloatingActionButton.extended(
      onPressed: () {
        if (_tabController.index == 1) {
          showDialog(
            context: context,
            builder: (context) => const CreateGroupProjectDialog(),
          );
        } else if (_tabController.index == 2) {
          showDialog(
            context: context,
            builder: (context) => const CreateTeamDialog(),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreatePostScreen()),
          );
        }
      },
      backgroundColor: const Color(0xFFEA580C),
      elevation: 4,
      icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 20),
      label: Text(
        _tabController.index == 1
            ? (loc.isBengali ? 'যৌথ প্রজেক্ট শুরু করুন' : 'Start Project')
            : (_tabController.index == 2
                ? (loc.isBengali ? 'নতুন দল গঠন' : 'Create Team')
                : (loc.isBengali ? 'পোস্ট লিখুন' : 'Create Post')),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5),
      ),
    );
  }

  // --- TAB 1: FEED & DISCUSSIONS ---
  Widget _buildFeedTab(AppLoc loc) {
    final posts = ref.watch(communityPostsProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        // Cooperative Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF7ED), Color(0xFFFEF3C7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEA580C).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.groups_rounded, color: Color(0xFFEA580C), size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.isBengali
                          ? 'একসাথে উৎপাদন করুন, বড় অর্ডার পূরণ করুন!'
                          : 'Produce together, fulfill large orders!',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: Color(0xFF9A3412),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      loc.isBengali
                          ? 'কারিগর দল গড়ে কাঁচামাল ৩০% কমে কিনুন এবং বড় B2B অর্ডার সহজে ভাগ করে নিন।'
                          : 'Form guilds, save 30% on bulk materials, and split large orders.',
                      style: const TextStyle(fontSize: 11.5, color: Color(0xFFB45309)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        ...posts.map((p) {
          final isLiked = p.isLiked;

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFFFFF7ED),
                      child: Text(
                        p.authorName.substring(0, 1),
                        style: const TextStyle(
                          color: Color(0xFFEA580C),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.authorName,
                            style: const TextStyle(
                              color: Color(0xFF0F172A),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            p.authorBadge,
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      p.timeAgo,
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getTagBg(p.tagType),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    p.tag,
                    style: TextStyle(
                      color: _getTagColor(p.tagType),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  loc.isBengali ? p.contentBn : p.contentEn,
                  style: const TextStyle(
                    color: Color(0xFF334155),
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    InkWell(
                      onTap: () => ref.read(communityPostsProvider.notifier).toggleLike(p.id),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              size: 20,
                              color: isLiked ? const Color(0xFFDC2626) : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${p.likes}',
                              style: TextStyle(
                                color: isLiked ? const Color(0xFFDC2626) : const Color(0xFF64748B),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Row(
                      children: [
                        const Icon(Icons.chat_bubble_outline_rounded, size: 19, color: Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Text(
                          '${p.comments} মন্তব্য',
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.reply_rounded, size: 20, color: Color(0xFF64748B)),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(loc.isBengali ? 'ইনবক্সে যোগাযোগ লিংক প্রস্তুত' : 'Direct inquiry started'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 60),
      ],
    );
  }

  // --- TAB 2: BULK PRODUCTION & GROUP PROJECTS ---
  Widget _buildBulkProductionTab(AppLoc loc) {
    final projects = ref.watch(groupProjectsProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        // Highlight Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.factory_outlined, color: goldenYellow, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    loc.isBengali ? 'যৌথ বৃহৎ উৎপাদন কেন্দ্র' : 'Co-Op Bulk Production Hub',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                loc.isBengali
                    ? 'সরকারি টেন্ডার, মেগা এক্সপোর্ট এবং উৎসবের বাল্ক অর্ডারে দলগতভাবে কোটা নিন। একা নয়, সবাই মিলে বড় অঙ্কের আয় করুন।'
                    : 'Claim manufacturing quotas on Govt tenders, export consignments, and festival bulk purchase orders.',
                style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _statChip(loc.isBengali ? 'সক্রিয় প্রজেক্ট' : 'Active Orders', '${projects.length} টি'),
                  _statChip(loc.isBengali ? 'মোট বরাদ্দ' : 'Total Pool Value', '₹১০ লক্ষ+'),
                  _statChip(loc.isBengali ? 'কাঁচামাল সাশ্রয়' : 'Bulk Savings', '২৫-৩০%'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        Text(
          loc.isBengali ? 'চলমান বৃহৎ অর্ডার ও যৌথ প্রকল্প' : 'Open Bulk Production Projects',
          style: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),

        ...projects.map((proj) {
          final isFull = proj.claimedUnits >= proj.totalUnits;

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.inventory_2_rounded, color: Color(0xFFEA580C), size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              proj.craftCategory,
                              style: const TextStyle(
                                color: Color(0xFF2563EB),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            proj.title,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '🏛️ ${proj.clientName}',
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Order Numbers Breakdown
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _miniInfo(loc.isBengali ? 'মোট মূল্য' : 'Value', '₹${proj.totalValue}', const Color(0xFF047857)),
                      Container(width: 1, height: 24, color: const Color(0xFFCBD5E1)),
                      _miniInfo(loc.isBengali ? 'পিস প্রতি' : 'Per Unit', '₹${proj.unitPrice}', const Color(0xFF0F172A)),
                      Container(width: 1, height: 24, color: const Color(0xFFCBD5E1)),
                      _miniInfo(loc.isBengali ? 'সময়সীমা' : 'Deadline', proj.deadline.split(' ')[0], const Color(0xFFEA580C)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Progress Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.isBengali
                          ? 'কোটা পূরণ: ${proj.claimedUnits}/${proj.totalUnits} টি'
                          : 'Quota: ${proj.claimedUnits}/${proj.totalUnits} units',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
                    ),
                    Text(
                      '${(proj.progress * 100).toInt()}% পূরণ',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFEA580C)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: proj.progress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFF1F5F9),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isFull ? const Color(0xFF059669) : const Color(0xFFEA580C),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFEA580C)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFFEA580C)),
                        label: Text(
                          loc.isBengali ? 'বিস্তারিত দেখুন' : 'Details',
                          style: const TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GroupProjectDetailScreen(projectId: proj.id),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFull ? const Color(0xFF64748B) : const Color(0xFFEA580C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: Icon(isFull ? Icons.check_circle_outline : Icons.add_task_rounded, size: 18),
                        label: Text(
                          isFull
                              ? (loc.isBengali ? 'কোটা পূর্ণ' : 'Full')
                              : (loc.isBengali ? 'কোটা নিন ➔' : 'Claim Quota ➔'),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GroupProjectDetailScreen(projectId: proj.id),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 60),
      ],
    );
  }

  // --- TAB 3: ARTISAN TEAMS & GUILDS ---
  Widget _buildTeamsTab(AppLoc loc) {
    final teams = ref.watch(artisanTeamsProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              loc.isBengali ? 'সক্রিয় কারিগর দল ও সমবায়' : 'Artisan Guilds & Collectives',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const CreateTeamDialog(),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 18, color: Color(0xFFEA580C)),
              label: Text(
                loc.isBengali ? 'নতুন দল' : 'New Guild',
                style: const TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        ...teams.map((team) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFED7AA)),
                      ),
                      alignment: Alignment.center,
                      child: Text(team.avatarEmoji, style: const TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            team.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '📍 ${team.district}, ${team.state} | দলপ্রধান: ${team.leaderName}',
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  team.description,
                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155), height: 1.4),
                ),
                const SizedBox(height: 12),

                // Stats & Skills
                Row(
                  children: [
                    _teamStatBadge('👥 ${team.memberCount} জন সদস্য', const Color(0xFFEFF6FF), const Color(0xFF2563EB)),
                    const SizedBox(width: 8),
                    _teamStatBadge('⚡ মাসিক ক্ষমতা: ${team.monthlyCapacity}', const Color(0xFFECFDF5), const Color(0xFF059669)),
                    const SizedBox(width: 8),
                    _teamStatBadge('${team.rating} ⭐', const Color(0xFFFEF3C7), const Color(0xFFD97706)),
                  ],
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF2563EB)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                loc.isBengali
                                    ? '🎉 ${team.name} এ যোগদানের আবেদন পাঠানো হয়েছে!'
                                    : 'Membership request sent to ${team.name}!',
                              ),
                              backgroundColor: const Color(0xFF059669),
                            ),
                          );
                        },
                        child: Text(
                          loc.isBengali ? 'দলে যোগদানের আবেদন' : 'Request to Join',
                          style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 12.5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      icon: const Icon(Icons.chat_outlined, size: 16),
                      label: Text(
                        loc.isBengali ? 'কথা বলুন' : 'Chat',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                      ),
                      onPressed: () {
                        context.push('/chat/team_${team.id}');
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 60),
      ],
    );
  }

  // --- TAB 4: ARTISAN DIRECTORY ---
  Widget _buildArtisansDirectoryTab(AppLoc loc) {
    final artisans = ref.watch(artisanDirectoryProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        Text(
          loc.isBengali ? 'সহযোগী কারিগর খুঁজুন' : 'Artisan Directory & Collaborators',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          loc.isBengali
              ? 'আপনার এলাকার দক্ষ শিল্পীদের সাথে যোগাযোগ করুন ও যৌথভাবে কাজ করুন।'
              : 'Find talented artisans to partner with on large custom projects.',
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 14),

        ...artisans.map((art) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFFFFF7ED),
                  child: Text(art.avatarEmoji, style: const TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            art.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded, color: Color(0xFF2563EB), size: 16),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '🎨 ${art.craft} | 📍 ${art.district}',
                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '⭐ ${art.rating} (${art.completedOrders} সম্পন্ন) • ${art.experienceYears} বছর অভিজ্ঞতা',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF059669), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEA580C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          loc.isBengali
                              ? '🤝 ${art.name}-কে আপনার দলে আমন্ত্রণের অনুরোধ পাঠানো হয়েছে!'
                              : 'Collaboration invite sent to ${art.name}!',
                        ),
                        backgroundColor: const Color(0xFF059669),
                      ),
                    );
                  },
                  child: Text(
                    loc.isBengali ? 'আমন্ত্রণ' : 'Invite',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget _statChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: goldenYellow, fontSize: 12.5, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _miniInfo(String label, String val, Color valColor) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
        const SizedBox(height: 2),
        Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: valColor)),
      ],
    );
  }

  Widget _teamStatBadge(String text, Color bg, Color textCol) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(color: textCol, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }

  Color _getTagBg(String tagType) {
    switch (tagType) {
      case 'bulk_order':
        return const Color(0xFFEFF6FF);
      case 'raw_materials':
        return const Color(0xFFECFDF5);
      case 'success':
        return const Color(0xFFFEF3C7);
      case 'scheme':
        return const Color(0xFFFDF4FF);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color _getTagColor(String tagType) {
    switch (tagType) {
      case 'bulk_order':
        return const Color(0xFF2563EB);
      case 'raw_materials':
        return const Color(0xFF059669);
      case 'success':
        return const Color(0xFFD97706);
      case 'scheme':
        return const Color(0xFF9333EA);
      default:
        return const Color(0xFF475569);
    }
  }
}
